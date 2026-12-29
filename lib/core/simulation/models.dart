/// Part A (expected actions completed) or Part B (key actions missed or late).
enum Course {
  a('Improving'),
  b('Deteriorating');

  const Course(this.label);
  final String label;
}

enum Rhythm { sinus, stDepression, peakedT, wideComplex }

/// Null means the scenario gives no value (shown as `--`).
class Vitals {
  const Vitals({
    required this.hr,
    required this.sys,
    required this.dia,
    this.map,
    this.spo2,
    this.etco2,
    this.rr,
    required this.temp,
    this.rhythm = Rhythm.sinus,
    this.note,
  });

  final int hr, sys, dia;
  final int? map, spo2, etco2, rr;
  final double temp;
  final Rhythm rhythm;
  final String? note;

  /// Sounds the monitor alarm. These limits are the app's, not the scenario's.
  bool get critical => sys < 70 || hr < 40 || (spo2 != null && spo2! <= 90);
}

class Lab {
  const Lab(this.name, this.value, [this.unit = '']);
  final String name;
  final num value;
  final String unit;

  /// Teaching targets from the scenario's "Lab Sampling Schedule and Targets".
  /// Null when the scenario sets no target for this test.
  bool? get onTarget => switch (name) {
        'Hb' => value > 7,
        'Platelets' => value > 75,
        'INR' => value < 1.5,
        'Fibrinogen' => value > 2,
        'iCa' => value > 1.1,
        'Lactate' => value < 2.5,
        'pH' => value > 7.3,
        'BE' => value > -5,
        'FIBTEM A5' => value > 10,
        _ => null,
      };
}

class Stage {
  const Stage({
    required this.actions,
    required this.vitals,
    required this.clinical,
    required this.labs,
    this.readAloud,
    this.moderatorNote,
    this.bloodLossMl,
    this.products,
    this.urine,
  });

  final List<String> actions;
  final Vitals vitals;
  final String clinical;
  final List<Lab> labs;

  /// What the moderator says to the resident.
  final String? readAloud;

  /// Never shown on the resident display.
  final String? moderatorNote;
  final int? bloodLossMl;
  final String? products;
  final String? urine;
}

class Block {
  const Block({
    this.minute,
    required this.title,
    this.send,
    this.target,
    this.labTitle = 'Lab printout',
    this.labsReady = true,
    this.vitalsOnRequest = false,
    required this.a,
    this.b,
  });

  /// Case minute, or null in a scenario without a clock.
  final int? minute;
  final String title;

  /// Tests to send and targets to reach.
  final String? send, target;
  final String labTitle;

  /// False when results are handed over only after the resident asks.
  final bool labsReady;

  /// True when the resident has to ask before seeing the monitor.
  final bool vitalsOnRequest;

  final Stage a;

  /// Null in a scenario with a single course.
  final Stage? b;

  Stage stage(Course c) => c == Course.a ? a : (b ?? a);
}

class Scenario {
  const Scenario({
    required this.id,
    required this.title,
    required this.shortTitle,
    required this.patient,
    required this.injuries,
    this.timing,
    this.dataNote,
    this.startMinuteOfDay,
    this.showTargets = true,
    required this.blocks,
  });

  final String id, title, shortTitle, patient, injuries;
  final String? timing;

  /// Where the lab values come from, shown under the scenario.
  final String? dataNote;

  /// Clock time of minute 0; null when the scenario has no clock.
  final int? startMinuteOfDay;

  /// Marks lab values as on or off target for the moderator.
  final bool showTargets;
  final List<Block> blocks;

  bool get timed => startMinuteOfDay != null;
  bool get branching => blocks.any((b) => b.b != null);

  String label(int i) => blocks[i].minute == null ? 'Step ${i + 1}' : 'T+${blocks[i].minute}';

  /// The trauma timeline only names blocks in Part A; T+0 is shared by both parts.
  String heading(int i, Course c) => c == Course.a || i == 0 ? '${label(i)}  ${blocks[i].title}' : label(i);

  String clock(int minute) {
    final m = startMinuteOfDay! + minute;
    return '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
  }
}
