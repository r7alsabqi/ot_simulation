import 'package:flutter_test/flutter_test.dart';
import 'package:ot_simulation/core/data/session_repository.dart';
import 'package:ot_simulation/core/simulation/models.dart';
import 'package:ot_simulation/core/simulation/simulation_controller.dart';
import 'package:ot_simulation/core/simulation/trauma_scenario.dart';

void main() {
  late SimulationController c;
  setUp(() => c = SimulationController(traumaScenario));
  tearDown(() => c.dispose());

  test('scenario has seven 10-minute blocks and MAPs match the pressures', () {
    expect([for (final b in traumaScenario.blocks) b.minute], [0, 10, 20, 30, 40, 50, 60]);
    for (final b in traumaScenario.blocks) {
      for (final s in [b.a, b.b!]) {
        final v = s.vitals;
        if (v.map != null) expect(v.map, closeTo(v.dia + (v.sys - v.dia) / 3, 1), reason: 'T+${b.minute}');
      }
    }
  });

  test('labs stay hidden until sent; T+10 Part A uses the T+0 sample', () {
    c.next();
    expect(c.labsAvailable, isFalse);
    c.previous();
    c.sendLabs();
    c.next();
    expect(c.labsAvailable, isTrue);
    c.setCourse(Course.b);
    expect(c.labsAvailable, isFalse);
    c.sendLabs();
    expect(c.labsAvailable, isTrue);
  });

  test('ML at T+20 Part B follows the TXA tick', () {
    num ml() => c.labs.firstWhere((l) => l.name == 'ML').value;
    expect(traumaScenario.blocks[0].a.actions[txaActionIndex], startsWith('TXA'));
    c..next()..next()..setCourse(Course.b);
    expect(ml(), 22);
    c..previous()..previous()..toggleAction(txaActionIndex)..next()..next()..setCourse(Course.b);
    expect(ml(), 6);
  });

  test('ROSC is only offered in the Part B arrest', () {
    for (var i = 0; i < 4; i++) {
      c.next();
    }
    expect(c.canRosc, isFalse);
    c.setCourse(Course.b);
    expect(c.vitals.sys, 40);
    c.setRosc(true);
    expect((c.vitals.hr, c.vitals.sys, c.vitals.dia), (110, 74, 40));
  });

  test('block timer stops when the update is due and the clock follows', () {
    expect(c.caseClock, '14:45');
    c.tick(const Duration(minutes: 1));
    expect(c.caseClock, '14:50');
    c.tick(const Duration(minutes: 5));
    expect(c.updateDue, isTrue);
    expect(c.caseClock, '14:55');
    c.next();
    expect(c.updateDue, isFalse);
  });

  test('session survives a JSON round trip', () {
    c..toggleAction(0)..sendLabs()..next()..setCourse(Course.b)..toggleAction(1);
    final s = SimSession.from(c);
    final r = SimSession.fromJson(s.toJson());
    expect(r.courses, s.courses);
    expect(r.labsSent, {0});
    expect(r.done(traumaScenario), 2);
  });
}
