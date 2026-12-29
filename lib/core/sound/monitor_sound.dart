import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

import 'monitor_sound_native.dart' if (dart.library.js_interop) 'monitor_sound_web.dart';

/// Sounds of the patient monitor.
abstract class MonitorSound {
  const MonitorSound();

  /// The real sounds for this platform.
  factory MonitorSound.audio() => createMonitorSound();

  /// One pulse beep. The pitch falls with SpO₂; null (no trace) uses the lowest.
  void beat(int? spo2);
  void alarm();

  /// True while the browser is holding sound back until the user taps the page.
  ValueListenable<bool> get blocked => const AlwaysStoppedAnimation(false);

  static const alarmTone = 'alarm';
  static String beepTone(int? spo2) => 'beep_${toneFor(spo2)}';

  /// Tones exist for even values from 86 to 100.
  static int toneFor(int? spo2) => ((spo2 ?? 86).clamp(86, 100) ~/ 2) * 2;
  static List<String> get allTones => [for (var i = 86; i <= 100; i += 2) 'beep_$i', alarmTone];
}

class SilentMonitorSound extends MonitorSound {
  const SilentMonitorSound();
  @override
  void beat(int? spo2) {}
  @override
  void alarm() {}
}
