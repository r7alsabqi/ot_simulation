import 'package:material_ui/material_ui.dart';

import '../../core/data/session_repository.dart';
import '../../core/monitor_sound.dart';
import '../../core/simulation/models.dart';
import '../../core/simulation/simulation_controller.dart';
import '../theme.dart';
import '../widgets/glass.dart';
import '../widgets/patient_monitor.dart';
import 'debrief_screen.dart';

class SimulationScreen extends StatefulWidget {
  const SimulationScreen({super.key, required this.controller, required this.repository, required this.sound});
  final SimulationController controller;
  final SessionRepository repository;
  final MonitorSound sound;

  @override
  State<SimulationScreen> createState() => _SimulationScreenState();
}

class _SimulationScreenState extends State<SimulationScreen> {
  SimulationController get c => widget.controller;

  /// Resident display hides the course, expected actions and moderator notes.
  bool _resident = false;
  bool _soundOn = true;

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    c.finish();
    final session = SimSession.from(c);
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.repository.save(session);
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('The session could not be saved. The debrief is still available.')));
    }
    if (!mounted) return;
    nav.pushReplacement(MaterialPageRoute<void>(
      builder: (_) => DebriefScreen(scenario: c.scenario, session: session),
    ));
  }

  Future<void> _leave() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave this simulation?'),
        content: const Text('Progress in this session will not be saved.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep going')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Leave')),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _leave();
        },
        child: GlassScaffold(
          child: ListenableBuilder(
            listenable: c,
            builder: (context, _) {
              final wide = MediaQuery.sizeOf(context).width >= 980;
              const gap = SizedBox(height: 16, width: 16);
              final monitor = PatientMonitor(
                vitals: c.vitals,
                large: _resident && wide,
                sound: _soundOn ? widget.sound : const SilentMonitorSound(),
              );
              return ListView(
                padding: EdgeInsets.symmetric(horizontal: wide ? 28 : 14, vertical: 16),
                children: [
                  _header(),
                  gap,
                  if (_resident) ...[
                    monitor,
                    gap,
                    if (wide)
                      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Expanded(child: _clinical()),
                        gap,
                        Expanded(child: _labs()),
                      ])
                    else ...[_clinical(), gap, _labs()],
                  ] else ...[
                    _timeline(),
                    gap,
                    _controls(),
                    gap,
                    if (wide)
                      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Expanded(flex: 11, child: Column(children: [monitor, gap, _clinical()])),
                        gap,
                        Expanded(flex: 10, child: Column(children: [_actions(), gap, _labs()])),
                      ])
                    else ...[monitor, gap, _actions(), gap, _clinical(), gap, _labs()],
                  ],
                  const SizedBox(height: 28),
                ],
              );
            },
          ),
        ),
      );

  Widget _header() => Row(children: [
        if (!_resident) ...[
          GlassIconButton(icon: Icons.arrow_back_rounded, tooltip: 'Leave simulation', onTap: _leave),
          const SizedBox(width: 14),
        ],
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c.caseClock,
                style: const TextStyle(fontSize: 32, height: 1.1, fontWeight: FontWeight.w800, fontFeatures: tabular)),
            Text(
              _resident ? c.scenario.patient : c.block.heading(c.course),
              style: const TextStyle(fontSize: 15, color: Palette.muted),
            ),
          ]),
        ),
        GlassIconButton(
          icon: _soundOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
          tooltip: _soundOn ? 'Mute monitor' : 'Turn monitor sound on',
          onTap: () => setState(() => _soundOn = !_soundOn),
        ),
        const SizedBox(width: 10),
        GlassIconButton(
          icon: _resident ? Icons.tune_rounded : Icons.tv_rounded,
          tooltip: _resident ? 'Moderator console' : 'Resident display',
          onTap: () => setState(() => _resident = !_resident),
        ),
      ]);

  Widget _timeline() => Glass(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Row(children: [
          for (var i = 0; i < c.scenario.blocks.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Column(children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: LinearProgressIndicator(
                      minHeight: 9,
                      value: i < c.index ? 1 : (i == c.index ? c.progress : 0),
                      color: courseColor(c.courses[i]),
                      backgroundColor: i == c.index ? const Color(0x66FFFFFF) : const Color(0x2EFFFFFF),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'T+${c.scenario.blocks[i].minute}',
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 13,
                      fontFeatures: tabular,
                      fontWeight: i == c.index ? FontWeight.w800 : FontWeight.w500,
                      color: i == c.index ? Palette.text : Palette.muted,
                    ),
                  ),
                ]),
              ),
            ),
        ]),
      );

  Widget _controls() => Wrap(
        spacing: 12,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          GlassSegments<Course>(
            values: Course.values,
            selected: c.course,
            label: (v) => v.label,
            color: courseColor,
            onChanged: c.setCourse,
          ),
          if (c.index > 0)
            GlassIconButton(icon: Icons.skip_previous_rounded, tooltip: 'Previous block', onTap: c.previous),
          if (!c.updateDue)
            GlassButton(
              label: c.running ? 'Pause' : 'Play',
              icon: c.running ? Icons.pause_rounded : Icons.play_arrow_rounded,
              onTap: c.running ? c.pause : c.play,
            ),
          if (c.isLast)
            GlassButton(label: 'Finish and debrief', icon: Icons.flag_rounded, tint: Palette.pink, onTap: _finish)
          else
            GlassButton(
              label: c.updateDue ? 'Update due: go to T+${c.block.minute + 10}' : 'Go to T+${c.block.minute + 10}',
              icon: Icons.skip_next_rounded,
              tint: c.updateDue ? Palette.pink : Palette.violet,
              onTap: c.next,
            ),
          if (c.canRosc)
            GlassButton(
              label: c.rosc ? 'Undo ROSC' : 'ROSC achieved',
              icon: Icons.favorite_rounded,
              tint: Palette.mint,
              onTap: () => c.setRosc(!c.rosc),
            ),
        ],
      );

  Widget _actions() {
    final actions = c.stage.actions;
    final done = [for (var i = 0; i < actions.length; i++) i].where(c.isDone).length;
    return Glass(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SectionTitle(
          c.course == Course.a || c.index == 0 ? 'Expected actions' : 'Needed now',
          trailing: Text('$done of ${actions.length}', style: const TextStyle(fontFeatures: tabular, fontSize: 15)),
        ),
        for (var i = 0; i < actions.length; i++)
          Semantics(
            checked: c.isDone(i),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => c.toggleAction(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(
                    c.isDone(i) ? Icons.check_circle_rounded : Icons.circle_outlined,
                    color: c.isDone(i) ? Palette.mint : Palette.muted,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(actions[i], style: const TextStyle(fontSize: 16, height: 1.4))),
                ]),
              ),
            ),
          ),
        if (c.stage.moderatorNote != null) ...[
          const SizedBox(height: 10),
          Text('Moderator: ${c.stage.moderatorNote}',
              style: const TextStyle(color: Palette.amber, fontSize: 15, height: 1.4)),
        ],
      ]),
    );
  }

  Widget _clinical() {
    final s = c.stage;
    final facts = {
      if (s.bloodLossMl != null) 'Cumulative loss': '${s.bloodLossMl} mL',
      if (s.products != null) 'Given': s.products!,
      if (s.urine != null) 'Urine': s.urine!,
    };
    return Glass(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SectionTitle('Clinical picture'),
        Text(s.clinical, style: const TextStyle(fontSize: 16, height: 1.5)),
        const SizedBox(height: 8),
        for (final f in facts.entries)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 124, child: Text(f.key, style: const TextStyle(color: Palette.muted, fontSize: 15))),
              Expanded(child: Text(f.value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
            ]),
          ),
      ]),
    );
  }

  Widget _labs() {
    final sent = c.labsSent.contains(c.index);
    return Glass(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SectionTitle(c.index == 0 ? 'ED results, 14:15' : 'Lab printout'),
        if (c.labsAvailable)
          Wrap(spacing: 10, runSpacing: 10, children: [for (final l in c.labs) _labTile(l)])
        else
          Text(_resident ? 'No results. Labs have not been sent.' : 'Results stay hidden until the resident sends labs.',
              style: const TextStyle(color: Palette.muted, fontSize: 15)),
        if (!_resident) ...[
          const SizedBox(height: 16),
          Text('Send: ${c.block.send}', style: const TextStyle(fontSize: 14, height: 1.4, color: Palette.muted)),
          const SizedBox(height: 4),
          Text('Targets: ${c.block.target}', style: const TextStyle(fontSize: 14, height: 1.4, color: Palette.muted)),
          const SizedBox(height: 14),
          if (sent)
            const Row(children: [
              Icon(Icons.check_circle_rounded, color: Palette.mint, size: 20),
              SizedBox(width: 8),
              Text('Labs sent', style: TextStyle(fontWeight: FontWeight.w700)),
            ])
          else
            Align(
              alignment: Alignment.centerLeft,
              child: GlassButton(
                label: 'Mark labs sent', icon: Icons.science_rounded, tint: Palette.cyan, onTap: c.sendLabs),
            ),
        ],
      ]),
    );
  }

  Widget _labTile(Lab l) {
    // Whether a value meets its target is a teaching cue, so the resident never sees it.
    final on = _resident ? null : l.onTarget;
    final decimals = switch (l.name) { 'pH' || 'iCa' => 2, 'Hb' || 'INR' || 'Fibrinogen' || 'Lactate' || 'K' || 'Creatinine' => 1, _ => 0 };
    return Container(
      width: 108,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0x55080420), borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(l.name, maxLines: 1, style: const TextStyle(fontSize: 13, color: Palette.muted))),
          if (on != null)
            Icon(on ? Icons.check_rounded : Icons.priority_high_rounded,
                size: 15, color: on ? Palette.mint : Palette.amber, semanticLabel: on ? 'On target' : 'Off target'),
        ]),
        const SizedBox(height: 2),
        Text.rich(TextSpan(
          text: l.value.toStringAsFixed(decimals),
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700, fontFeatures: tabular),
          children: [TextSpan(text: ' ${l.unit}', style: const TextStyle(fontSize: 12, color: Palette.muted))],
        )),
      ]),
    );
  }
}
