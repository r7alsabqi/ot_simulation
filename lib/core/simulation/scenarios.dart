import 'car_crash_scenario.dart';
import 'models.dart';
import 'trauma_scenario.dart';

/// Every scenario offered on the home screen.
const scenarios = [carCrashScenario, traumaScenario];

Scenario? scenarioById(String id) => scenarios.where((s) => s.id == id).firstOrNull;
