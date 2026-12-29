import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:web/web.dart' as web;

import 'monitor_sound.dart';

MonitorSound createMonitorSound() => _WebMonitorSound();

/// Plays every tone through one audio context.
///
/// Browsers, Safari above all, only let sound start from a tap. On a resident's device the
/// first beep comes long after their last tap, so the context is opened by the first tap
/// anywhere on the page and kept open. Later taps reopen it, for example after a phone was locked.
class _WebMonitorSound extends MonitorSound {
  _WebMonitorSound() {
    final unlock = ((web.Event _) => _unlock()).toJS;
    for (final type in ['pointerdown', 'pointerup', 'touchend', 'mousedown', 'click', 'keydown']) {
      web.window.addEventListener(type, unlock, true.toJS);
    }
  }

  web.AudioContext? _context;
  final _tones = <String, web.AudioBuffer>{};
  final _blocked = ValueNotifier(false);

  @override
  ValueListenable<bool> get blocked => _blocked;

  @override
  void beat(int? spo2) => _play(MonitorSound.beepTone(spo2));

  @override
  void alarm() => _play(MonitorSound.alarmTone);

  void _unlock() {
    var context = _context;
    if (context == null) {
      // Lets the monitor sound on iPhones even when the ring switch is on silent.
      final navigator = web.window.navigator as JSObject;
      if (navigator.has('audioSession')) {
        (navigator['audioSession'] as JSObject?)?['type'] = 'playback'.toJS;
      }
      context = _context = web.AudioContext();
      _loadTones(context);
    }
    if (context.state != 'running') {
      context.resume().toDart.then((_) => _blocked.value = false, onError: (_) {});
    }
  }

  Future<void> _loadTones(web.AudioContext context) async {
    for (final name in MonitorSound.allTones) {
      try {
        final data = await rootBundle.load('assets/sounds/$name.wav');
        // A copy, because the browser takes the buffer over while decoding.
        final bytes = Uint8List.fromList(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
        _tones[name] = await context.decodeAudioData(bytes.buffer.toJS).toDart;
      } catch (e) {
        debugPrint('Monitor tone $name failed to load: $e');
      }
    }
  }

  void _play(String name) {
    final context = _context;
    if (context == null || context.state != 'running') {
      _blocked.value = true;
      return;
    }
    _blocked.value = false;
    final tone = _tones[name];
    if (tone == null) return; // still loading
    context.createBufferSource()
      ..buffer = tone
      ..connect(context.destination)
      ..start();
  }
}
