import 'package:material_ui/material_ui.dart';

import 'core/data/session_repository.dart';
import 'core/monitor_sound.dart';
import 'core/supabase/supabase_config.dart';
import 'ui/screens/home_screen.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.init();
  runApp(OtSimulationApp(repository: SessionRepository.auto(), sound: AudioMonitorSound()));
}

class OtSimulationApp extends StatelessWidget {
  const OtSimulationApp({super.key, required this.repository, this.sound = const SilentMonitorSound()});
  final SessionRepository repository;
  final MonitorSound sound;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'OT Simulation',
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        home: HomeScreen(repository: repository, sound: sound),
      );
}
