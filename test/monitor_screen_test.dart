import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ot_simulation/core/data/session_repository.dart';
import 'package:ot_simulation/core/sound/monitor_sound.dart';
import 'package:ot_simulation/main.dart';

class _Recorder extends MonitorSound {
  int beats = 0;
  @override
  void beat(int? spo2) => beats++;
  @override
  void alarm() {}
}

void main() {
  for (final size in const [Size(390, 844), Size(844, 390), Size(1440, 900)]) {
    testWidgets('full-screen monitor at ${size.width.toInt()}x${size.height.toInt()}', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Future<void> tap(Finder f) async {
        await tester.ensureVisible(f);
        await tester.pump();
        await tester.tap(f);
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
      }

      final sound = _Recorder();
      await tester.pumpWidget(OtSimulationApp(repository: InMemorySessionRepository(), sound: sound));
      await tester.pump();
      await tap(find.text('Start simulation'));
      await tap(find.byTooltip('Resident display'));
      expect(find.text('90/54'), findsNothing);
      await tap(find.text('Ask for the vitals, then tap to show the monitor'));

      // Only the monitor is on screen, and only one monitor beeps.
      expect(find.text('90/54'), findsOneWidget);
      expect(find.text('Clinical picture'), findsNothing);
      sound.beats = 0;
      for (var i = 0; i < 600; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(sound.beats, closeTo(112 / 2, 1));

      await tap(find.byTooltip('Mute monitor'));
      sound.beats = 0;
      await tester.pump(const Duration(seconds: 2));
      expect(sound.beats, 0);

      await tap(find.byTooltip('Close monitor'));
      await tester.drag(find.byType(ListView), const Offset(0, 2000)); // back to the header
      await tester.pump(const Duration(seconds: 1));
      expect(find.byTooltip('Turn monitor sound on'), findsOneWidget);
      expect(find.text('Ask for the vitals, then tap to show the monitor'), findsNothing);
    });
  }
}
