import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../supabase/supabase_config.dart';

class RoomSnapshot {
  const RoomSnapshot({required this.scenarioId, required this.state, required this.age});
  final String scenarioId;
  final Map<String, dynamic> state;

  /// Time since the moderator last changed the state, by the server's clock.
  final Duration age;
}

class RoomCodeTaken implements Exception {}

/// Where live rooms are kept.
abstract class RoomStore {
  /// Throws [RoomCodeTaken] if the code is in use.
  Future<void> create(String code, String scenarioId, Map<String, dynamic> state);
  Future<void> update(String code, Map<String, dynamic> state);

  /// Null when there is no such room.
  Future<RoomSnapshot?> fetch(String code);

  /// Calls [onChange] when the room changes and [onOnline] when the link comes or goes.
  /// Returns a function that stops listening.
  void Function() watch(String code, {required void Function() onChange, required void Function(bool) onOnline});

  /// Null in demo mode: two devices need the shared database.
  static RoomStore? auto() => SupabaseConfig.isConnected ? SupabaseRoomStore(Supabase.instance.client) : null;
}

/// Table `live_rooms` – see supabase/migrations.
class SupabaseRoomStore implements RoomStore {
  SupabaseRoomStore(this._db);
  final SupabaseClient _db;

  @override
  Future<void> create(String code, String scenarioId, Map<String, dynamic> state) async {
    // Clear this moderator's old rooms. Row level security limits this to their own.
    final yesterday = DateTime.now().toUtc().subtract(const Duration(days: 1)).toIso8601String();
    await _db.from('live_rooms').delete().lt('updated_at', yesterday);
    try {
      await _db.from('live_rooms').insert({'code': code, 'scenario_id': scenarioId, 'state': state});
    } on PostgrestException catch (e) {
      if (e.code == '23505') throw RoomCodeTaken();
      rethrow;
    }
  }

  @override
  Future<void> update(String code, Map<String, dynamic> state) =>
      _db.from('live_rooms').update({'state': state}).eq('code', code);

  @override
  Future<RoomSnapshot?> fetch(String code) async {
    final r = await _db.rpc<dynamic>('get_live_room', params: {'p_code': code});
    if (r == null) return null;
    final m = Map<String, dynamic>.from(r as Map);
    return RoomSnapshot(
      scenarioId: m['scenario_id'] as String,
      state: Map<String, dynamic>.from(m['state'] as Map),
      age: Duration(milliseconds: (m['age_ms'] as num).toInt()),
    );
  }

  @override
  void Function() watch(String code, {required void Function() onChange, required void Function(bool) onOnline}) {
    RealtimeChannel? channel;
    Timer? retry;
    var stopped = false;

    // The client library does not always join again after a refused join, which happens
    // when the first device wakes an idle project. So each failure starts a new channel.
    void connect() {
      final current = channel = _db.channel('room:$code', opts: const RealtimeChannelConfig(private: true));
      current.onBroadcast(event: 'changed', callback: (_) => onChange()).subscribe((status, error) {
        if (stopped || !identical(current, channel)) return;
        final online = status == RealtimeSubscribeStatus.subscribed;
        onOnline(online);
        if (online) {
          onChange(); // catch up after joining or reconnecting
          return;
        }
        debugPrint('Live room link lost ($status): $error');
        channel = null;
        _db.removeChannel(current).ignore();
        retry = Timer(const Duration(seconds: 2), connect);
      });
    }

    connect();
    return () {
      stopped = true;
      retry?.cancel();
      final current = channel;
      if (current != null) _db.removeChannel(current).ignore();
    };
  }
}
