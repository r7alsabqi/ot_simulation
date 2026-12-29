import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Sounds of the patient monitor.
abstract class MonitorSound {
  /// One pulse beep. The pitch falls with SpO₂; null (no trace) uses the lowest.
  void beat(int? spo2);
  void alarm();
}

class SilentMonitorSound implements MonitorSound {
  const SilentMonitorSound();
  @override
  void beat(int? spo2) {}
  @override
  void alarm() {}
}

/// Plays the tones in assets/sounds. Players are created on first use, because
/// browsers only allow audio after the user has tapped something.
class AudioMonitorSound implements MonitorSound {
  final _players = <String, Future<AudioPlayer>>{};

  @override
  void beat(int? spo2) => _play('beep_${toneFor(spo2)}');

  @override
  void alarm() => _play('alarm');

  /// Tones exist for even values from 86 to 100.
  static int toneFor(int? spo2) => ((spo2 ?? 86).clamp(86, 100) ~/ 2) * 2;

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
