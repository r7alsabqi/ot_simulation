import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/sound/monitor_sound.dart';
import '../../core/simulation/models.dart';
import '../theme.dart';
import 'glass.dart';

class PatientMonitor extends StatefulWidget {
  const PatientMonitor({super.key, required this.vitals, this.large = false, this.fill = false, this.sound = const SilentMonitorSound()});
  final Vitals vitals;
  final bool large;

  /// Stretches over all available space, without the glass panel.
  final bool fill;
  final MonitorSound sound;

  @override
  State<PatientMonitor> createState() => _PatientMonitorState();
}

class _PatientMonitorState extends State<PatientMonitor> with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(vsync: this, duration: const Duration(minutes: 10))
    ..addListener(_playSounds)
    ..repeat();
  int? _beat, _alarm;

  /// Beeps as each QRS peak reaches the right edge; alarms every 5 seconds.
  void _playSounds() {
    final now = _clock.value * 600;
    final v = widget.vitals;
    final beat = (now * v.hr / 60 - _qrsPeak).floor();
    if (_beat != null && beat != _beat) widget.sound.beat(v.spo2);
    _beat = beat;
    final alarm = v.critical ? now ~/ 5 : null;
    if (alarm != null && alarm != _alarm) widget.sound.alarm();
    _alarm = alarm;
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.vitals;
    final h = widget.large ? 120.0 : 84.0;
    String s(num? n) => n?.toString() ?? '--';
    if (widget.fill) return _filled(v, s);
    return Glass(
      dark: true,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _row('HR', s(v.hr), 'bpm', MonitorPalette.ecg, h, _ecgWave(v)),
        _row('SpO₂', s(v.spo2), '%', MonitorPalette.spo2, h, _plethWave(v)),
        _row('EtCO₂', s(v.etco2), 'mmHg', MonitorPalette.co2, h,
            // Slower sweep, as on real monitors, so several breaths are visible. With no
            // EtCO₂ in the scenario the shape is still drawn, but the number stays `--`.
            _capnoWave(v),
            pxPerSecond: 28),
        const SizedBox(height: 10),
        Wrap(spacing: 32, runSpacing: 12, children: [
          _Number('BP', '${v.sys}/${v.dia}', 'mmHg', MonitorPalette.pressure, widget.large),
          _Number('MAP', s(v.map), 'mmHg', MonitorPalette.pressure, widget.large),
          _Number('Temp', v.temp.toStringAsFixed(1), '°C', MonitorPalette.temp, widget.large),
          if (v.rr != null) _Number('RR', s(v.rr), '/min', MonitorPalette.co2, widget.large),
        ]),
        if (v.note != null) ...[
          const SizedBox(height: 14),
          Text(v.note!, style: const TextStyle(color: MonitorPalette.co2, fontSize: 15, fontWeight: FontWeight.w600)),
        ],
      ]),
    );
  }

  Widget _filled(Vitals v, String Function(num?) s) => LayoutBuilder(builder: (context, box) {
        final numbers = (box.maxWidth * .26).clamp(110.0, 420.0);
        Widget row(String name, String value, String unit, Color c, double Function(double) wave,
                {double pxPerSecond = 95}) =>
            Expanded(
              child: Row(children: [
                Expanded(
                  child: RepaintBoundary(
                    child: CustomPaint(size: Size.infinite, painter: _WavePainter(_clock, c, wave, pxPerSecond)),
                  ),
                ),
                const SizedBox(width: 20),
                SizedBox(width: numbers, child: SizedBox.expand(child: _Number.fill(name, value, unit, c))),
              ]),
            );
        Widget cell(int flex, String name, String value, String unit, Color c) => Expanded(
              flex: flex,
              child: Padding(padding: const EdgeInsets.only(right: 20), child: SizedBox.expand(child: _Number.fill(name, value, unit, c))),
            );
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          row('HR', s(v.hr), 'bpm', MonitorPalette.ecg, _ecgWave(v)),
          row('SpO₂', s(v.spo2), '%', MonitorPalette.spo2, _plethWave(v)),
          row('EtCO₂', s(v.etco2), 'mmHg', MonitorPalette.co2, _capnoWave(v), pxPerSecond: 28),
          Expanded(
            child: Row(children: [
              cell(5, 'BP', '${v.sys}/${v.dia}', 'mmHg', MonitorPalette.pressure),
              cell(3, 'MAP', s(v.map), 'mmHg', MonitorPalette.pressure),
              cell(3, 'Temp', v.temp.toStringAsFixed(1), '°C', MonitorPalette.temp),
              if (v.rr != null) cell(3, 'RR', s(v.rr), '/min', MonitorPalette.co2),
            ]),
          ),
          if (v.note != null)
            Text(v.note!, style: const TextStyle(color: MonitorPalette.co2, fontSize: 18, fontWeight: FontWeight.w600)),
        ]);
      });

  Widget _row(String name, String value, String unit, Color c, double h, double Function(double) wave,
          {double pxPerSecond = 95}) =>
      SizedBox(
        height: h,
        child: Row(children: [
          Expanded(
            child: RepaintBoundary(
              child: CustomPaint(size: Size.infinite, painter: _WavePainter(_clock, c, wave, pxPerSecond)),
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(width: widget.large ? 150 : 104, child: _Number(name, value, unit, c, widget.large)),
        ]),
      );
}

class _Number extends StatelessWidget {
  const _Number(this.name, this.value, this.unit, this.color, this.large) : fill = false;

  /// Grows to the space available.
  const _Number.fill(this.name, this.value, this.unit, this.color)
      : large = false,
        fill = true;
  final String name, value, unit;
  final Color color;
  final bool large, fill;

  @override
  Widget build(BuildContext context) => FittedBox(
        fit: fill ? BoxFit.contain : BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('$name  $unit', style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w600)),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: large ? 58 : 38,
              height: 1.1,
              fontWeight: FontWeight.w700,
              fontFeatures: tabular,
            ),
          ),
        ]),
      );
}

/// Illustrative waveforms: they follow the rate and rhythm, not real signals.
class _WavePainter extends CustomPainter {
  _WavePainter(this.clock, this.color, this.wave, this.pxPerSecond) : super(repaint: clock);
  final AnimationController clock;
  final Color color;
  final double Function(double seconds) wave;
  final double pxPerSecond;

  @override
  void paint(Canvas canvas, Size size) {
    final now = clock.value * 600;
    final path = Path();
    for (var x = 0.0; x <= size.width; x += .5) {
      final y = size.height * (.78 - .6 * wave(now - (size.width - x) / pxPerSecond));
      x == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round
        ..shader = LinearGradient(colors: [color.withValues(alpha: .1), color], stops: const [0, .3])
            .createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_WavePainter old) => true;
}

double _bump(double p, double center, double width) => math.exp(-math.pow((p - center) / width, 2).toDouble());

double Function(double) _ecgWave(Vitals v) => (t) => _ecg(t * v.hr / 60, v.rhythm);
double Function(double) _plethWave(Vitals v) =>
    (t) => v.spo2 == null ? 0 : _pleth(t * v.hr / 60) * (v.spo2! < 92 ? .4 : 1);
double Function(double) _capnoWave(Vitals v) =>
    (t) => _capno(t * (v.rr ?? 14) / 60) * ((v.etco2 ?? 30) / 40).clamp(0.0, 1.0);

const _qrsPeak = .32;

double _ecg(double beats, Rhythm r) {
  final p = beats % 1;
  if (r == Rhythm.wideComplex) return .75 * _bump(p, .35, .09) - .3 * _bump(p, .58, .1);
  final qrs = _bump(p, _qrsPeak, .02) - .16 * _bump(p, .28, .016) - .22 * _bump(p, .365, .018);
  final st = r == Rhythm.stDepression ? -.17 * _bump(p, .45, .06) : 0;
  final t = r == Rhythm.peakedT ? .62 * _bump(p, .6, .035) : .2 * _bump(p, .62, .055);
  return .1 * _bump(p, .16, .03) + qrs + st + t;
}

double _pleth(double beats) {
  final p = beats % 1;
  return .85 * _bump(p, .3, .13) + .35 * _bump(p, .58, .12);
}

double _capno(double breaths) {
  final p = breaths % 1;
  if (p < .35) return 0;
  if (p < .42) return (p - .35) / .07 * .85;
  if (p < .85) return .85 + (p - .42) / .43 * .15;
  return p < .9 ? (1 - (p - .85) / .05) : 0;
}
