import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr/qr.dart';

import '../theme.dart';

const _liveSite = 'https://r7alsabqi.github.io/ot_simulation/';

/// Link that opens the join screen with the code filled in.
Uri roomLink(String code) =>
    (kIsWeb ? Uri.base.removeFragment() : Uri.parse(_liveSite)).replace(queryParameters: {'room': code});

class ShareRoomDialog extends StatelessWidget {
  const ShareRoomDialog({super.key, required this.code});
  final String code;

  @override
  Widget build(BuildContext context) {
    final link = roomLink(code);
    final local = link.host == 'localhost' || link.host == '127.0.0.1';
    return AlertDialog(
      title: const Text('Connect the resident\'s screen'),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 340,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('On the other device, scan this code, or choose "Join as resident" and type:'),
            const SizedBox(height: 14),
            SelectableText(
              code,
              style: const TextStyle(
                  fontSize: 40, fontWeight: FontWeight.w800, letterSpacing: 6, color: Palette.primary),
            ),
            const SizedBox(height: 14),
            Semantics(
              image: true,
              label: 'QR code for room $code',
              child: Container(
                width: 220,
                height: 220,
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: CustomPaint(painter: _QrPainter(link.toString())),
              ),
            ),
            if (local) ...[
              const SizedBox(height: 12),
              const Text(
                'This copy runs only on this computer, so other devices cannot open its link.',
                style: TextStyle(color: Palette.warning),
              ),
            ],
          ]),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Clipboard.setData(ClipboardData(text: link.toString())),
          child: const Text('Copy link'),
        ),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Done')),
      ],
    );
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.data)
      : _image = QrImage(QrCode(payload: QrPayload.fromString(data), errorCorrectLevel: QrErrorCorrectLevel.medium));
  final String data;
  final QrImage _image;

  @override
  void paint(Canvas canvas, Size size) {
    final n = _image.moduleCount;
    final cell = size.shortestSide / n;
    final paint = Paint()
      ..color = Colors.black
      ..isAntiAlias = false;
    for (var r = 0; r < n; r++) {
      for (var c = 0; c < n; c++) {
        if (_image.isDark(r, c)) canvas.drawRect(Rect.fromLTWH(c * cell, r * cell, cell + .5, cell + .5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.data != data;
}
