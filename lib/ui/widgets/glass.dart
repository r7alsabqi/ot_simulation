import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Colourful backdrop that the glass panels blur and refract.
class GlassScaffold extends StatelessWidget {
  const GlassScaffold({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: BackdropGroup(
          child: Stack(children: [
            const Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _AuroraPainter()))),
            Positioned.fill(child: SafeArea(bottom: false, child: child)),
          ]),
        ),
      );
}

class _AuroraPainter extends CustomPainter {
  const _AuroraPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B1464), Color(0xFF3A0F63), Color(0xFF07304F)],
        ).createShader(rect),
    );
    void blob(double x, double y, double r, Color c) {
      final center = Offset(size.width * x, size.height * y);
      final radius = size.longestSide * r;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(colors: [c, c.withValues(alpha: 0)])
              .createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }

    blob(.08, .10, .34, const Color(0xCC7C3AED));
    blob(.92, .06, .32, const Color(0xBBFF3D8B));
    blob(.55, .45, .30, const Color(0x8800B8FF));
    blob(.05, .92, .36, const Color(0xAA00C2B2));
    blob(.95, .88, .34, const Color(0x99FF8A3D));
  }

  @override
  bool shouldRepaint(_AuroraPainter old) => false;
}

/// Liquid glass panel: blurred backdrop, soft tint, bright rim and top sheen.
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = 28,
    this.tint,
    this.dark = false,
    this.onTap,
    this.selected,
    this.label,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color? tint;

  /// Darker glass, for the patient monitor.
  final bool dark;
  final VoidCallback? onTap;
  final bool? selected;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    final base = dark ? const Color(0xFF050314) : (tint ?? Colors.white);
    final (hi, lo) = dark ? (.62, .74) : (tint == null ? (.20, .07) : (.85, .55));
    Widget body = Padding(padding: padding, child: child);
    if (onTap != null) {
      body = Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkWell(borderRadius: r, onTap: onTap, child: body),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: const [BoxShadow(color: Color(0x33050018), blurRadius: 28, offset: Offset(0, 14))],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: BackdropFilter.grouped(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: CustomPaint(
            foregroundPainter: _RimPainter(radius),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [base.withValues(alpha: hi), base.withValues(alpha: lo)],
                ),
              ),
              child: Material(type: MaterialType.transparency, child: body),
            ),
          ),
        ),
      ),
    );
  }
}

class _RimPainter extends CustomPainter {
  const _RimPainter(this.radius);
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(.75);
    final rr = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xCCFFFFFF), Color(0x22FFFFFF), Color(0x11FFFFFF), Color(0x77FFFFFF)],
          stops: [0, .35, .7, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_RimPainter old) => old.radius != radius;
}

class GlassButton extends StatelessWidget {
  const GlassButton({super.key, required this.label, this.icon, required this.onTap, this.tint});
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  final Color? tint;

  /// Dark text on light tints keeps the label readable.
  Color get _ink => (tint?.computeLuminance() ?? 0) > .5 ? Palette.ink : Palette.text;

  @override
  Widget build(BuildContext context) => Glass(
        radius: 24,
        tint: tint,
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
          if (icon != null) ...[Icon(icon, size: 20, color: _ink), const SizedBox(width: 8)],
          Flexible(child: Text(label, style: TextStyle(color: _ink, fontWeight: FontWeight.w700, fontSize: 15))),
        ]),
      );
}

class GlassIconButton extends StatelessWidget {
  const GlassIconButton({super.key, required this.icon, required this.tooltip, required this.onTap});
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: tooltip,
        child: Glass(
          radius: 24,
          padding: const EdgeInsets.all(12),
          onTap: onTap,
          child: Icon(icon, size: 22, color: Palette.text),
        ),
      );
}

/// Pill-shaped segmented control.
class GlassSegments<T> extends StatelessWidget {
  const GlassSegments({
    super.key,
    required this.values,
    required this.selected,
    required this.label,
    required this.onChanged,
    this.color,
  });

  final List<T> values;
  final T selected;
  final String Function(T) label;
  final Color Function(T)? color;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Glass(
        radius: 26,
        padding: const EdgeInsets.all(4),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (final v in values)
            Flexible(
              child: Semantics(
                button: true,
                selected: v == selected,
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () => onChanged(v),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      color: v == selected ? (color?.call(v) ?? Colors.white) : Colors.transparent,
                    ),
                    child: Text(
                      label(v),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: v == selected ? Palette.ink : Palette.text,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ]),
      );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(children: [
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
          ),
          ?trailing,
        ]),
      );
}
