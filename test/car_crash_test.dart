import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ot_simulation/core/data/session_repository.dart';
import 'package:ot_simulation/core/simulation/car_crash_scenario.dart';
import 'package:ot_simulation/main.dart';

void main() {
  test('three steps, one course, no clock, and MAPs match', () {
    expect(carCrashScenario.blocks, hasLength(3));
    expect(carCrashScenario.branching, isFalse);
    expect(carCrashScenario.timed, isFalse);
    for (final b in carCrashScenario.blocks) {
      final v = b.a.vitals;
      expect(v.map, closeTo(v.dia + (v.sys - v.dia) / 3, 1));
      expect(v.critical, isFalse);
    }
  });

  for (final width in const [390.0, 1440.0]) {
    testWidgets('played through at ${width.toInt()} wide', (tester) async {
      tester.view.physicalSize = Size(width, 3600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Future<void> tap(Finder f) async {
        await tester.tap(f);
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
      }

      final repo = InMemorySessionRepository();
      await tester.pumpWidget(OtSimulationApp(repository: repo));
      await tester.pump();
      expect(find.text('90/54'), findsNothing, reason: 'home must not give the vitals away');
      await tap(find.text('Start simulation'));

      // The resident sees neither vitals nor labs, nor the hint, until they ask.
      await tap(find.byTooltip('Resident display'));
      expect(find.text('90/54'), findsNothing);
      expect(find.text('Hb'), findsNothing);
      expect(find.textContaining('hint'), findsNothing);
      await tap(find.byTooltip('Moderator console'));
      expect(find.textContaining('hint'), findsOneWidget);
      expect(find.text('Deteriorating'), findsNothing);
      expect(find.text('Play'), findsNothing);
      await tap(find.text('Ask for vitals'));
      await tap(find.text('Show vitals to resident'));
      await tap(find.text('Mark labs sent'));
      await tap(find.byTooltip('Resident display'));
      expect(find.text('90/54'), findsOneWidget);
      expect(find.text('Hb'), findsOneWidget);
      await tap(find.byTooltip('Moderator console'));

      await tap(find.text('Go to Step 2'));
      expect(find.text('82/48'), findsOneWidget);
      expect(find.text('0 of 9'), findsOneWidget);
      await tap(find.text('Do ABG'));
      await tap(find.text('Go to Step 3'));
      expect(find.text('118/70'), findsOneWidget);
      await tap(find.text('Finish and debrief'));
      expect(find.text('2 of 12 actions completed'), findsOneWidget);
      expect((await repo.list()).single.scenarioId, carCrashScenario.id);
      await tap(find.byTooltip('Home'));
      expect(find.text('2/12'), findsOneWidget);
    });
  }
}
