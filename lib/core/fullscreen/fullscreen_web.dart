import 'dart:js_interop';

import 'package:web/web.dart';

/// Some browsers (iPhone Safari, embedded panes) refuse full screen. The monitor
/// still fills the page there, so failures are ignored.
Future<void> enterFullscreen() async {
  try {
    await document.documentElement?.requestFullscreen().toDart;
  } catch (_) {}
}

Future<void> exitFullscreen() async {
  try {
    if (document.fullscreenElement != null) await document.exitFullscreen().toDart;
  } catch (_) {}
}
