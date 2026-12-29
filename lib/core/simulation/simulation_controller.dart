import 'dart:async';

import 'package:flutter/foundation.dart';

import 'models.dart';
import 'trauma_scenario.dart';

/// Runs one session. The moderator, not the app, decides which course is played.
class SimulationController extends ChangeNotifier {
  SimulationController(this.scenario, {this.blockLength = const Duration(minutes: 2)})
    : courses = List.filled(scenario.blocks.length, Course.a);

  final Scenario scenario;

  /// Real time used to play one 10-minute block.
  final Duration blockLength;

  /// Course played in each block.
  final List<Course> courses;
  final Set<String> completed = {};
  final Set<int> labsSent = {};
  final Set<int> _vitalsShown = {};

  int index = 0;
  bool rosc = false;
  bool finished = false;
  Duration elapsed = Duration.zero;
  Timer? _timer;

  Block get block => scenario.blocks[index];
  Course get course => courses[index];
  Stage get stage => block.stage(course);
  bool get isLast => index == scenario.blocks.length - 1;
  bool get running => _timer != null;
  bool get updateDue => elapsed >= blockLength;
  double get progress => (elapsed.inMilliseconds / blockLength.inMilliseconds).clamp(0, 1).toDouble();

  /// Case clock, moving through the 10 minutes as the block plays.
  /// Without a clock, this is the step number.
  String get caseClock => scenario.timed
      ? scenario.clock(block.minute! + (isLast ? 0 : (progress * 10).floor()))
      : 'Step ${index + 1} of ${scenario.blocks.length}';

  bool get canRosc => index == 4 && course == Course.b;

  Vitals get vitals =>
      canRosc && rosc ? const Vitals(hr: 110, sys: 74, dia: 40, temp: 34.2, note: 'ROSC') : stage.vitals;

  /// Labs are handed over only when sent. ED results are there on arrival, and
  /// the T+10 Part A results belong to the T+0 sample.
  bool get labsAvailable =>
      block.labsReady || labsSent.contains(index) || (index == 1 && course == Course.a && labsSent.contains(0));

  List<Lab> get labs => [
    for (final l in stage.labs)
      if (index == 2 && course == Course.b && l.name == 'ML' && txaGiven) const Lab('ML', 6, '%') else l,
  ];

  bool get txaGiven => completed.contains(actionKey(0, Course.a, txaActionIndex));

  /// T+0 is the same in both courses, so its ticks are shared.
  static String actionKey(int block, Course c, int action) => '$block-${block == 0 ? 'a' : c.name}-$action';

  bool isDone(int action) => completed.contains(actionKey(index, course, action));

  void toggleAction(int action) {
    final k = actionKey(index, course, action);
    completed.contains(k) ? completed.remove(k) : completed.add(k);
    notifyListeners();
  }

  /// Whether the resident may see the monitor.
  bool get vitalsAvailable => !block.vitalsOnRequest || _vitalsShown.contains(index);

  void showVitals() {
    _vitalsShown.add(index);
    notifyListeners();
  }

  void sendLabs() {
    labsSent.add(index);
    notifyListeners();
  }

  void setCourse(Course c) {
    courses[index] = c;
    notifyListeners();
  }

  void setRosc(bool v) {
    rosc = v;
    notifyListeners();
  }

  void play() {
    if (!scenario.timed || running || updateDue || finished) return;
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) => tick(const Duration(milliseconds: 250)));
    notifyListeners();
  }

  void pause() {
    _timer?.cancel();
    _timer = null;
    notifyListeners();
  }

  @visibleForTesting
  void tick(Duration d) {
    elapsed += d;
    if (updateDue) {
      elapsed = blockLength;
      pause();
    } else {
      notifyListeners();
    }
  }

  /// Moves to the next block; the course carries on until the moderator changes it.
  void next() {
    if (isLast) return;
    final wasRunning = running;
    final c = course;
    index++;
    courses[index] = c;
    elapsed = Duration.zero;
    if (!wasRunning) play();
    notifyListeners();
  }

  void previous() {
    if (index == 0) return;
    pause();
    index--;
    elapsed = Duration.zero;
    notifyListeners();
  }

  /// Everything another device needs to show the same moment of the case.
  Map<String, dynamic> snapshot() => {
        'index': index,
        'course': course.name,
        'vitals': _vitalsShown.toList(),
        'labs': labsSent.toList(),
        'rosc': rosc,
        'txa': txaGiven,
        'running': running,
        'elapsed_ms': elapsed.inMilliseconds,
        'block_ms': blockLength.inMilliseconds,
      };

  /// Follows another device; [age] is how long ago the snapshot was taken.
  void applySnapshot(Map<String, dynamic> s, Duration age) {
    Iterable<int> ints(Object? v) => (v as List? ?? const []).cast<num>().map((n) => n.toInt());
    _timer?.cancel();
    _timer = null;
    index = ((s['index'] as num?)?.toInt() ?? 0).clamp(0, scenario.blocks.length - 1);
    courses[index] = s['course'] == Course.b.name ? Course.b : Course.a;
    _vitalsShown
      ..clear()
      ..addAll(ints(s['vitals']));
    labsSent
      ..clear()
      ..addAll(ints(s['labs']));
    rosc = s['rosc'] == true;
    final txa = actionKey(0, Course.a, txaActionIndex);
    s['txa'] == true ? completed.add(txa) : completed.remove(txa);
    final playing = s['running'] == true;
    elapsed = Duration(milliseconds: (s['elapsed_ms'] as num?)?.toInt() ?? 0) + (playing ? age : Duration.zero);
    if (elapsed > blockLength) elapsed = blockLength;
    if (playing) play();
    notifyListeners();
  }

  void finish() {
    finished = true;
    pause();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
