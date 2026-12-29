import 'package:material_ui/material_ui.dart';

import 'core/data/session_repository.dart';
import 'core/live/room_store.dart';
import 'core/sound/monitor_sound.dart';
import 'core/supabase/supabase_config.dart';
import 'ui/screens/home_screen.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.init();
  runApp(OtSimulationApp(repository: SessionRepository.auto(), sound: MonitorSound.audio(),
    rooms: RoomStore.auto(),
    roomCode: Uri.base.queryParameters['room'],
  ));
}

class OtSimulationApp extends StatelessWidget {
  const OtSimulationApp({super.key, required this.repository, this.sound = const SilentMonitorSound(), this.rooms, this.roomCode});
  final SessionRepository repository;
  final MonitorSound sound;
  final RoomStore? rooms;
  final String? roomCode;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'OT Simulation',
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        home: HomeScreen(repository: repository, sound: sound, rooms: rooms, roomCode: roomCode),
      );
}
