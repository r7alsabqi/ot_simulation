import 'package:material_ui/material_ui.dart';

import '../../core/data/session_repository.dart';
import '../../core/simulation/models.dart';
import '../theme.dart';
import '../widgets/glass.dart';

class DebriefScreen extends StatelessWidget {
  const DebriefScreen({super.key, required this.scenario, required this.session});
  final Scenario scenario;
  final SimSession session;

  @override
  Widget build(BuildContext context) => GlassScaffold(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860),
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Row(
              children: [
                GlassIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: 'Home',
                  onTap: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 14),
                const Text('Debrief', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
              ],
            ),
            const SizedBox(height: 18),
            Glass(
              tint: Palette.blue,
              child: Text(
                '${session.done(scenario)} of ${session.total(scenario)} actions completed',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white),
              ),
            ),
            for (var i = 0; i < scenario.blocks.length; i++) ...[const SizedBox(height: 14), _block(i)],
            const SizedBox(height: 28),
          ],
        ),
      ),
    ),
  );

  Widget _block(int i) {
    final b = scenario.blocks[i];
    final course = session.courses[i];
    final stage = b.stage(course);
    return Glass(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(
            scenario.heading(i, course),
            trailing: !scenario.branching
                ? null
                : Text(
                    course.label,
                    style: TextStyle(color: courseColor(course), fontWeight: FontWeight.w700),
                  ),
          ),
          for (var a = 0; a < stage.actions.length; a++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    session.isDone(i, a) ? Icons.check_circle_rounded : Icons.cancel_outlined,
                    size: 21,
                    color: session.isDone(i, a) ? Palette.success : Palette.warning,
                    semanticLabel: session.isDone(i, a) ? 'Completed' : 'Missed',
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(stage.actions[a], style: const TextStyle(fontSize: 15, height: 1.4))),
                ],
              ),
            ),
          if (stage.actions.isEmpty) const Text('No actions expected in this step.', style: TextStyle(fontSize: 15)),
          if (b.send != null)
            Text(
              session.labsSent.contains(i) ? 'Labs sent' : 'Labs not sent',
              style: const TextStyle(fontSize: 14, color: Palette.muted),
            ),
        ],
      ),
    );
  }
}
