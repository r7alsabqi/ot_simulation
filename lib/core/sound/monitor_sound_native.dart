import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import 'monitor_sound.dart';

MonitorSound createMonitorSound() => _NativeMonitorSound();

class _NativeMonitorSound extends MonitorSound {
  final _players = <String, Future<AudioPlayer>>{};

  @override
  void beat(int? spo2) => _play(MonitorSound.beepTone(spo2));

  @override
  void alarm() => _play(MonitorSound.alarmTone);

  Future<AudioPlayer> _load(String name) async {
    final p = AudioPlayer();
    await p.setReleaseMode(ReleaseMode.stop);
    await p.setSource(AssetSource('sounds/$name.wav'));
    return p;
  }

  Future<void> _play(String name) async {
    try {
      final p = await (_players[name] ??= _load(name));
      await p.stop();
      await p.resume();
    } catch (e) {
      debugPrint('Monitor sound failed: $e');
    }
  }
}
