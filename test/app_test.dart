import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ot_simulation/core/data/session_repository.dart';
import 'package:ot_simulation/main.dart';

void main() {
  // Tall enough that the lazy lists build every panel, so "findsNothing" is meaningful.
  for (final size in const [Size(390, 3600), Size(1440, 2400)]) {
    testWidgets('full session at ${size.width.toInt()} wide', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // The monitor animates forever, so pump fixed frames instead of settling.
      Future<void> settle() async {
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
      }

      Future<void> tap(Finder f) async {
        await tester.ensureVisible(f);
        await tester.pump();
        await tester.tap(f);
        await settle();
      }

      await tester.pumpWidget(OtSimulationApp(repository: InMemorySessionRepository()));
      await settle();
      await tap(find.text('Massive hemorrhage'));
      await tap(find.text('Start simulation'));
      expect(find.text('Expected actions'), findsOneWidget);

      await tap(find.byTooltip('Resident display'));
      expect(find.text('Expected actions'), findsNothing);
      expect(find.text('Deteriorating'), findsNothing);
      await tap(find.byTooltip('Moderator console'));

      await tap(find.text('Deteriorating'));
      for (var t = 10; t <= 60; t += 10) {
        await tap(find.text('Go to T+$t'));
      }
      await tap(find.text('Finish and debrief'));
      expect(find.text('Debrief'), findsOneWidget);
      await tap(find.byTooltip('Home'));
      expect(find.text('Past sessions'), findsOneWidget);
      expect(find.text('Finished simulations appear here with their debrief.'), findsNothing);
    });
  }
}
