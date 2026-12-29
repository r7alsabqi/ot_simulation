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
  String get caseClock => scenario.clock(block.minute + (isLast ? 0 : (progress * 10).floor()));

  bool get canRosc => index == 4 && course == Course.b;

  Vitals get vitals => canRosc && rosc
      ? const Vitals(hr: 110, sys: 74, dia: 40, temp: 34.2, note: 'ROSC')
      : stage.vitals;

  /// Labs are handed over only when sent. ED results are there on arrival, and
  /// the T+10 Part A results belong to the T+0 sample.
  bool get labsAvailable =>
      index == 0 || labsSent.contains(index) || (index == 1 && course == Course.a && labsSent.contains(0));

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
    if (running || updateDue || finished) return;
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
