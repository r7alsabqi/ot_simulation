import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../simulation/models.dart';
import '../simulation/scenarios.dart';
import '../simulation/simulation_controller.dart';
import 'room_store.dart';

/// Letters and digits that are hard to mix up (no I, O, 0 or 1).
const _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

String newRoomCode([Random? random]) {
  final r = random ?? Random.secure();
  return List.generate(6, (_) => _alphabet[r.nextInt(_alphabet.length)]).join();
}

/// Tidies a typed code; null if it cannot be a room code.
String? parseRoomCode(String input) {
  final code = input.toUpperCase().replaceAll(RegExp(r'[\s-]'), '');
  return RegExp('^[A-HJ-NP-Z2-9]{6}\$').hasMatch(code) ? code : null;
}

/// The moderator's side: sends every change of [controller] to the room.
class LiveHost {
  LiveHost._(this._store, this.controller, this.code, this._sent) {
    controller.addListener(_changed);
  }

  static Future<LiveHost> open(RoomStore store, SimulationController controller) async {
    for (var attempt = 0; ; attempt++) {
      final code = newRoomCode();
      final state = controller.snapshot();
      try {
        await store.create(code, controller.scenario.id, {...state, 'rev': 0});
        return LiveHost._(store, controller, code, _key(state)).._changed();
      } on RoomCodeTaken {
        if (attempt == 4) rethrow;
      }
    }
  }

  final RoomStore _store;
  final SimulationController controller;
  final String code;

  /// False while changes are not reaching the room.
  final online = ValueNotifier(true);

  String _sent;
  int _rev = 0;
  bool _sending = false, _closed = false;

  /// The clock ticks four times a second on both devices, so elapsed time alone is not a change.
  static String _key(Map<String, dynamic> state) => jsonEncode({...state}..remove('elapsed_ms'));

  void _changed() {
    if (!_sending) _send();
  }

  Future<void> _send() async {
    _sending = true;
    while (!_closed) {
      final state = controller.snapshot();
      final key = _key(state);
      if (key == _sent) break;
      try {
        await _store.update(code, {...state, 'rev': ++_rev});
        _sent = key;
        if (!_closed) online.value = true;
      } catch (_) {
        if (_closed) break;
        online.value = false;
        await Future<void>.delayed(const Duration(seconds: 2));
      }
    }
    _sending = false;
  }

  /// Tells the residents that the simulation is over.
  void close() {
    if (_closed) return;
    _closed = true;
    controller.removeListener(_changed);
    // Far above any update still on its way, so this one always wins.
    final last = {...controller.snapshot(), 'ended': true, 'rev': _rev + 1000};
    _store.update(code, last).catchError((_) {});
    online.dispose();
  }
}

/// The resident's side: a controller that only follows the room.
class LiveGuest {
  LiveGuest._(this._store, this.code, this.controller);

  /// Null when there is no such room or its scenario is not in this version of the app.
  static Future<LiveGuest?> join(RoomStore store, String code) async {
    final room = await store.fetch(code);
    final scenario = room == null ? null : scenarioById(room.scenarioId);
    if (room == null || scenario == null) return null;
    final guest = LiveGuest._(store, code, _controllerFor(scenario, room.state)).._apply(room);
    guest._start();
    return guest;
  }

  static SimulationController _controllerFor(Scenario s, Map<String, dynamic> state) =>
      SimulationController(s, blockLength: Duration(milliseconds: (state['block_ms'] as num?)?.toInt() ?? 120000));

  final RoomStore _store;
  final String code;
  final SimulationController controller;
  final online = ValueNotifier(true);
  final ended = ValueNotifier(false);

  int _rev = -1;
  bool _closed = false;
  late final void Function() _stop;
  late final Timer _resync;

  void _start() {
    _stop = _store.watch(code, onChange: _refresh, onOnline: (v) {
      if (!_closed) online.value = v;
    });
    // Safety net in case a live message is lost.
    _resync = Timer.periodic(const Duration(seconds: 10), (_) => _refresh());
  }

  Future<void> _refresh() async {
    try {
      final room = await _store.fetch(code);
      if (_closed) return;
      room == null ? ended.value = true : _apply(room);
    } catch (_) {
      // Keep showing the last state; the next message or resync tries again.
    }
  }

  void _apply(RoomSnapshot room) {
    final rev = (room.state['rev'] as num?)?.toInt() ?? 0;
    if (rev <= _rev) return;
    _rev = rev;
    controller.applySnapshot(room.state, room.age);
    ended.value = room.state['ended'] == true;
  }

  void close() {
    if (_closed) return;
    _closed = true;
    _stop();
    _resync.cancel();
    online.dispose();
    ended.dispose();
  }
}
