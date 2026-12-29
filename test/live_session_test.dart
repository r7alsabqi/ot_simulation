import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ot_simulation/core/data/session_repository.dart';
import 'package:ot_simulation/core/live/live_session.dart';
import 'package:ot_simulation/core/live/room_store.dart';
import 'package:ot_simulation/core/simulation/car_crash_scenario.dart';
import 'package:ot_simulation/core/simulation/models.dart';
import 'package:ot_simulation/core/simulation/simulation_controller.dart';
import 'package:ot_simulation/core/simulation/trauma_scenario.dart';
import 'package:ot_simulation/core/sound/monitor_sound.dart';
import 'package:ot_simulation/main.dart';

class BlockedSound extends MonitorSound {
  int beats = 0;
  @override
  final ValueNotifier<bool> blocked = ValueNotifier(false);
  @override
  void beat(int? spo2) {
    beats++;
    blocked.value = true;
  }

  @override
  void alarm() {}
}

class FakeRooms implements RoomStore {
  final rooms = <String, (String, Map<String, dynamic>)>{};
  final watchers = <void Function()>{};
  bool failing = false;
  int updates = 0;

  @override
  Future<void> create(String code, String scenarioId, Map<String, dynamic> state) async =>
      rooms[code] = (scenarioId, state);

  @override
  Future<void> update(String code, Map<String, dynamic> state) async {
    if (failing) throw Exception('offline');
    updates++;
    rooms[code] = (rooms[code]!.$1, state);
    for (final w in watchers.toList()) {
      w();
    }
  }

  @override
  Future<RoomSnapshot?> fetch(String code) async {
    final r = rooms[code];
    return r == null ? null : RoomSnapshot(scenarioId: r.$1, state: r.$2, age: Duration.zero);
  }

  @override
  void Function() watch(String code, {required void Function() onChange, required void Function(bool) onOnline}) {
    watchers.add(onChange);
    return () => watchers.remove(onChange);
  }
}

void main() {
  test('room codes', () {
    for (var i = 0; i < 200; i++) {
      expect(parseRoomCode(newRoomCode()), isNotNull);
    }
    expect(parseRoomCode(' abc-d23 '), 'ABCD23');
    expect(parseRoomCode('ABCD1O'), isNull);
    expect(parseRoomCode('ABC'), isNull);
  });

  testWidgets('resident follows course, labs, ROSC, TXA and clock', (tester) async {
    final rooms = FakeRooms();
    final mod = SimulationController(traumaScenario, blockLength: const Duration(minutes: 1));
    final host = await LiveHost.open(rooms, mod);
    final guest = (await LiveGuest.join(rooms, host.code))!;
    final res = guest.controller;
    expect(res.scenario.id, traumaScenario.id);
    expect(res.blockLength, const Duration(minutes: 1));

    mod
      ..toggleAction(txaActionIndex)
      ..next()
      ..next()
      ..setCourse(Course.b)
      ..sendLabs();
    await tester.pump();
    await tester.pump();
    expect((res.index, res.course, res.labsAvailable, res.running), (2, Course.b, true, true));
    expect(res.labs.firstWhere((l) => l.name == 'ML').value, 6);

    // The clock runs on both sides without being sent.
    final sent = rooms.updates;
    await tester.pump(const Duration(seconds: 5));
    expect(rooms.updates, sent);
    expect(res.elapsed, mod.elapsed);

    mod
      ..next()
      ..next()
      ..setRosc(true)
      ..pause();
    await tester.pump();
    await tester.pump();
    expect((res.index, res.vitals.sys, res.running), (4, 74, false));

    // Changes made while offline arrive afterwards.
    rooms.failing = true;
    mod.next();
    await tester.pump();
    expect(host.online.value, isFalse);
    expect(res.index, 4);
    rooms.failing = false;
    await tester.pump(const Duration(seconds: 3));
    expect(host.online.value, isTrue);
    expect(res.index, 5);

    host.close();
    await tester.pump();
    expect(guest.ended.value, isTrue);
    guest.close();
    mod.dispose();
    res.dispose();
  });

  testWidgets('resident device shows only what the moderator releases', (tester) async {
    tester.view.physicalSize = const Size(390, 3600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<void> settle() async {
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    Future<void> tap(Finder f) async {
      await tester.tap(f);
      await settle();
    }

    final sound = BlockedSound();
    final rooms = FakeRooms();
    final mod = SimulationController(carCrashScenario);
    final host = await LiveHost.open(rooms, mod);
    await tester.pumpWidget(OtSimulationApp(
        repository: InMemorySessionRepository(), sound: sound, rooms: rooms, roomCode: host.code.toLowerCase()));
    await settle();
    await tap(find.text('Join'));

    expect(find.text('Monitor not shown yet'), findsOneWidget);
    expect(find.text('Hb'), findsNothing);
    for (final hidden in ['Expected actions', 'Go to Step 2', 'Connect resident screen', 'Mark labs sent']) {
      expect(find.text(hidden), findsNothing, reason: hidden);
    }
    expect(find.byTooltip('Moderator console'), findsNothing);
    expect(find.byTooltip('Full-screen monitor'), findsNothing);
    // Tapping the panel must not release the vitals.
    await tester.tap(find.text('Monitor not shown yet'));
    await settle();
    expect(find.text('90/54'), findsNothing);
    expect(sound.beats, 0);

    mod
      ..showVitals()
      ..sendLabs();
    await settle();
    expect(find.text('90/54'), findsOneWidget);
    expect(find.text('Hb'), findsOneWidget);

    expect(sound.beats, greaterThan(0));
    const notice = 'Tap anywhere to turn on the monitor sound';
    expect(find.text(notice), findsOneWidget);
    sound.blocked.value = false;
    await tester.pump();
    expect(find.text(notice), findsNothing);

    // The full-screen monitor follows too, and closes when the case ends.
    await tap(find.byTooltip('Full-screen monitor'));
    mod.next();
    await settle();
    expect(find.text('82/48'), findsOneWidget);
    host.close();
    await settle();
    expect(find.text('The moderator has ended this simulation.'), findsOneWidget);
    expect(find.byTooltip('Close monitor'), findsNothing);

    await tap(find.byTooltip('Leave simulation'));
    await tap(find.text('Leave'));
    expect(find.text('Start simulation'), findsOneWidget);
    expect(rooms.watchers, isEmpty);
    mod.dispose();
  });

  testWidgets('moderator opens a room; a wrong code is explained', (tester) async {
    tester.view.physicalSize = const Size(1440, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<void> tap(Finder f) async {
      await tester.tap(f);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    final rooms = FakeRooms();
    await tester.pumpWidget(OtSimulationApp(repository: InMemorySessionRepository(), rooms: rooms));
    await tester.pump();
    await tap(find.text('Join as resident'));
    await tester.enterText(find.byType(TextField), 'ZZZZZZ');
    await tap(find.text('Join'));
    expect(find.textContaining('No simulation found'), findsOneWidget);
    await tap(find.text('Back'));

    await tap(find.text('Start simulation'));
    await tap(find.text('Connect resident screen'));
    final code = rooms.rooms.keys.single;
    expect(find.text(code), findsOneWidget);
    await tap(find.text('Done'));
    await tap(find.text('Go to Step 2'));
    expect(rooms.rooms[code]!.$2['index'], 1);
    await tap(find.byTooltip('Leave simulation'));
    await tap(find.text('Leave'));
    expect(rooms.rooms[code]!.$2['ended'], isTrue);
  });
}
