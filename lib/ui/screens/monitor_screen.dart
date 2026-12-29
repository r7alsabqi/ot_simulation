import 'package:material_ui/material_ui.dart';

import '../../core/fullscreen/fullscreen.dart';
import '../../core/sound/monitor_sound.dart';
import '../../core/simulation/simulation_controller.dart';
import '../theme.dart';
import '../widgets/patient_monitor.dart';

/// The patient monitor alone, filling the screen. It follows the running session.
class MonitorScreen extends StatefulWidget {
  const MonitorScreen({super.key, required this.controller, required this.sound, required this.soundOn});
  final SimulationController controller;
  final MonitorSound sound;
  final ValueNotifier<bool> soundOn;

  @override
  State<MonitorScreen> createState() => _MonitorScreenState();
}

class _MonitorScreenState extends State<MonitorScreen> {
  @override
  void dispose() {
    exitFullscreen();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: MonitorPalette.screen,
        body: SafeArea(
          child: ListenableBuilder(
            listenable: Listenable.merge([widget.controller, widget.soundOn, widget.sound.blocked]),
            builder: (context, _) {
              final on = widget.soundOn.value;
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  Row(children: [
                    Expanded(
                      child: Text(
                        '${widget.controller.scenario.patient}   ${widget.controller.caseClock}',
                        style: const TextStyle(color: MonitorPalette.temp, fontSize: 17, fontFeatures: tabular),
                      ),
                    ),
                    IconButton(
                      tooltip: on ? 'Mute monitor' : 'Turn monitor sound on',
                      color: MonitorPalette.temp,
                      onPressed: () => widget.soundOn.value = !on,
                      icon: Icon(on ? Icons.volume_up_rounded : Icons.volume_off_rounded),
                    ),
                    IconButton(
                      tooltip: 'Close monitor',
                      color: MonitorPalette.temp,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ]),
                  if (on && widget.sound.blocked.value)
                    const Text('Tap anywhere to turn on the monitor sound',
                        style: TextStyle(color: MonitorPalette.co2, fontSize: 18, fontWeight: FontWeight.w600)),
                  Expanded(
                    child: !widget.controller.vitalsAvailable
                        ? const Center(
                            child: Text('Monitor not shown yet',
                                style: TextStyle(color: MonitorPalette.temp, fontSize: 24)),
                          )
                        : PatientMonitor(
                      vitals: widget.controller.vitals,
                      fill: true,
                      sound: on ? widget.sound : const SilentMonitorSound(),
                    ),
                  ),
                ]),
              );
            },
          ),
        ),
      );
}
