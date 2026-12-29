import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ot_simulation/core/monitor_sound.dart';
import 'package:ot_simulation/core/simulation/models.dart';
import 'package:ot_simulation/core/simulation/trauma_scenario.dart';
import 'package:ot_simulation/ui/widgets/patient_monitor.dart';

class _Recorder implements MonitorSound {
  int beats = 0, alarms = 0;
  @override
  void beat(int? spo2) => beats++;
  @override
  void alarm() => alarms++;
}

void main() {
  Future<_Recorder> listen(WidgetTester tester, Vitals v) async {
    final r = _Recorder();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: PatientMonitor(vitals: v, sound: r))));
    for (var i = 0; i < 600; i++) {
      await tester.pump(const Duration(milliseconds: 50)); // 30 s
    }
    return r;
  }

  testWidgets('beeps at the heart rate and stays quiet when stable', (tester) async {
    final r = await listen(tester, traumaScenario.blocks[0].a.vitals);
    expect(r.beats, closeTo(118 / 2, 1));
    expect(r.alarms, 0);
  });

  testWidgets('alarms about every 5 seconds in the arrest', (tester) async {
    final r = await listen(tester, traumaScenario.blocks[4].b!.vitals);
    expect(r.beats, closeTo(38 / 2, 1));
    expect(r.alarms, inInclusiveRange(6, 7));
  });

  test('no Part A block alarms; T+10 to T+40 in Part B do', () {
    expect(traumaScenario.blocks.any((b) => b.a.vitals.critical), isFalse);
    expect([for (final b in traumaScenario.blocks) b.b!.vitals.critical],
        [false, true, true, true, true, false, false]);
  });

  test('a tone file exists for every SpO2', () {
    expect([null, 40, 88, 97, 100].map(AudioMonitorSound.toneFor), [86, 86, 88, 96, 100]);
  });
}
