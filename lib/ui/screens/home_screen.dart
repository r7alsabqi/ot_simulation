import 'package:material_ui/material_ui.dart';

import '../../core/data/session_repository.dart';
import '../../core/monitor_sound.dart';
import '../../core/simulation/models.dart';
import '../../core/simulation/simulation_controller.dart';
import '../../core/simulation/trauma_scenario.dart';
import '../../core/supabase/supabase_config.dart';
import '../theme.dart';
import '../widgets/glass.dart';
import '../widgets/patient_monitor.dart';
import 'debrief_screen.dart';
import 'simulation_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.repository, required this.sound});
  final SessionRepository repository;
  final MonitorSound sound;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _scenario = traumaScenario;
  int _minutes = 2;
  List<SimSession> _sessions = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final s = await widget.repository.list();
      if (mounted) setState(() => _sessions = s);
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not load past sessions. Check the connection and reopen the app.');
    }
  }

  Future<void> _start() async {
    final controller = SimulationController(_scenario, blockLength: Duration(minutes: _minutes));
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => SimulationScreen(controller: controller, repository: widget.repository, sound: widget.sound),
    ));
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final intro = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(
        _scenario.title,
        style: TextStyle(fontSize: wide ? 50 : 36, height: 1.08, fontWeight: FontWeight.w800, letterSpacing: -.8),
      ),
      const SizedBox(height: 14),
      Text(
        '${_scenario.patient}. ${_scenario.injuries}.',
        style: const TextStyle(fontSize: 18, height: 1.45, color: Palette.muted),
      ),
      const SizedBox(height: 20),
      const Text(
        'Injury 14:00, OR arrival 14:45. TXA window closes 17:00.',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Palette.amber),
      ),
      const SizedBox(height: 26),
      const Text('Real time per 10-minute block', style: TextStyle(fontSize: 14, color: Palette.muted)),
      const SizedBox(height: 8),
      GlassSegments<int>(
        values: const [1, 2, 5, 10],
        selected: _minutes,
        label: (m) => '$m min',
        onChanged: (m) => setState(() => _minutes = m),
      ),
      const SizedBox(height: 22),
      GlassButton(label: 'Start simulation', icon: Icons.play_arrow_rounded, tint: Palette.pink, onTap: _start),
    ]);
    final monitor = PatientMonitor(vitals: _scenario.blocks.first.a.vitals);

    return GlassScaffold(
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: wide ? 48 : 18, vertical: 22),
        children: [
          Row(children: [
            const Icon(Icons.monitor_heart_rounded, color: Palette.pink, size: 30),
            const SizedBox(width: 10),
            const Expanded(
              child: Text('OT Simulation', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
            ),
            Glass(
              radius: 18,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Text(SupabaseConfig.isConnected ? 'Connected' : 'Demo mode',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ),
          ]),
          SizedBox(height: wide ? 56 : 30),
          if (wide)
            Row(children: [
              Expanded(child: intro),
              const SizedBox(width: 48),
              Expanded(child: monitor),
            ])
          else ...[intro, const SizedBox(height: 28), monitor],
          const SizedBox(height: 40),
          Glass(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const SectionTitle('Past sessions'),
              if (_error != null)
                Text(_error!, style: const TextStyle(color: Palette.amber))
              else if (_sessions.isEmpty)
                const Text('Finished simulations appear here with their debrief.',
                    style: TextStyle(color: Palette.muted, fontSize: 15)),
              for (final s in _sessions) _sessionRow(s),
            ]),
          ),
          const SizedBox(height: 22),
          const Text(
            'For simulation teaching only. Check doses and targets against your institution\'s protocol. '
            'Lab values are constructed, not from a real patient.',
            style: TextStyle(color: Palette.muted, fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _sessionRow(SimSession s) {
    final t = s.finishedAt;
    String two(int n) => n.toString().padLeft(2, '0');
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => DebriefScreen(scenario: _scenario, session: s),
      )),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Row(children: [
          Expanded(
            child: Text('${t.year}-${two(t.month)}-${two(t.day)}  ${two(t.hour)}:${two(t.minute)}',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, fontFeatures: tabular)),
          ),
          for (final Course c in s.courses)
            Container(
              width: 9,
              height: 9,
              margin: const EdgeInsets.only(right: 4),
              decoration: BoxDecoration(color: courseColor(c), shape: BoxShape.circle),
            ),
          const SizedBox(width: 10),
          Text('${s.done(_scenario)}/${s.total(_scenario)}', style: const TextStyle(fontFeatures: tabular)),
          const Icon(Icons.chevron_right_rounded),
        ]),
      ),
    );
  }
}
