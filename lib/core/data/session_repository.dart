import 'package:supabase_flutter/supabase_flutter.dart';

import '../simulation/models.dart';
import '../simulation/simulation_controller.dart';
import '../supabase/supabase_config.dart';

class SimSession {
  SimSession({
    required this.scenarioId,
    required this.courses,
    required this.completed,
    required this.labsSent,
    DateTime? finishedAt,
  }) : finishedAt = finishedAt ?? DateTime.now();

  factory SimSession.from(SimulationController c) => SimSession(
        scenarioId: c.scenario.id,
        courses: List.of(c.courses),
        completed: Set.of(c.completed),
        labsSent: Set.of(c.labsSent),
      );

  factory SimSession.fromJson(Map<String, dynamic> j) => SimSession(
        scenarioId: j['scenario_id'] as String,
        courses: [for (final c in j['courses'] as List) Course.values.byName(c as String)],
        completed: {for (final k in j['completed'] as List) k as String},
        labsSent: {for (final i in j['labs_sent'] as List) i as int},
        finishedAt: DateTime.parse(j['finished_at'] as String).toLocal(),
      );

  final String scenarioId;
  final List<Course> courses;
  final Set<String> completed;
  final Set<int> labsSent;
  final DateTime finishedAt;

  bool isDone(int block, int action) =>
      completed.contains(SimulationController.actionKey(block, courses[block], action));

  int doneIn(Scenario s, int block) =>
      [for (var i = 0; i < s.blocks[block].stage(courses[block]).actions.length; i++) i]
          .where((i) => isDone(block, i))
          .length;

  int done(Scenario s) => [for (var b = 0; b < s.blocks.length; b++) doneIn(s, b)].fold(0, (a, b) => a + b);

  int total(Scenario s) =>
      [for (var b = 0; b < s.blocks.length; b++) s.blocks[b].stage(courses[b]).actions.length]
          .fold(0, (a, b) => a + b);

  Map<String, dynamic> toJson() => {
        'scenario_id': scenarioId,
        'courses': [for (final c in courses) c.name],
        'completed': completed.toList(),
        'labs_sent': labsSent.toList(),
        'finished_at': finishedAt.toUtc().toIso8601String(),
      };
}

abstract class SessionRepository {
  Future<List<SimSession>> list();
  Future<void> save(SimSession session);

  factory SessionRepository.auto() => SupabaseConfig.isConnected
      ? SupabaseSessionRepository(Supabase.instance.client)
      : InMemorySessionRepository();
}

/// Demo mode until the Supabase project is connected.
class InMemorySessionRepository implements SessionRepository {
  final _sessions = <SimSession>[];

  @override
  Future<List<SimSession>> list() async => List.of(_sessions);

  @override
  Future<void> save(SimSession session) async => _sessions.insert(0, session);
}

/// Table `sim_sessions` – see supabase/migrations.
class SupabaseSessionRepository implements SessionRepository {
  SupabaseSessionRepository(this._db);
  final SupabaseClient _db;

  @override
  Future<List<SimSession>> list() async {
    final rows = await _db.from('sim_sessions').select().order('finished_at', ascending: false);
    return rows.map(SimSession.fromJson).toList();
  }

  @override
  Future<void> save(SimSession session) => _db.from('sim_sessions').insert(session.toJson());
}
