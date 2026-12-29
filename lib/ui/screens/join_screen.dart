import 'package:material_ui/material_ui.dart';

import '../../core/data/session_repository.dart';
import '../../core/live/live_session.dart';
import '../../core/live/room_store.dart';
import '../../core/sound/monitor_sound.dart';
import '../theme.dart';
import '../widgets/glass.dart';
import 'simulation_screen.dart';

/// Where a resident enters the moderator's room code. A scanned link fills the code in,
/// but still needs a tap, because browsers only allow sound after one.
class JoinScreen extends StatefulWidget {
  const JoinScreen({super.key, required this.rooms, required this.repository, required this.sound, this.code});
  final RoomStore? rooms;
  final SessionRepository repository;
  final MonitorSound sound;
  final String? code;

  @override
  State<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends State<JoinScreen> {
  late final _code = TextEditingController(text: widget.code);
  bool _joining = false;
  late String? _error = widget.rooms == null
      ? 'This device is not connected to the server, so it cannot join. Check the internet connection and reload.'
      : null;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    final rooms = widget.rooms;
    if (rooms == null || _joining) return;
    final code = parseRoomCode(_code.text);
    if (code == null) {
      setState(() => _error = 'A room code has 6 letters and numbers. It never contains I, O, 0 or 1.');
      return;
    }
    setState(() {
      _joining = true;
      _error = null;
    });
    LiveGuest? guest;
    String? error;
    try {
      guest = await LiveGuest.join(rooms, code);
      if (guest == null) error = 'No simulation found with the code $code. Check it with the moderator.';
    } catch (_) {
      error = 'Could not reach the server. Check the internet connection and try again.';
    }
    if (!mounted) return guest?.close();
    if (guest == null) {
      setState(() {
        _joining = false;
        _error = error;
      });
      return;
    }
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (_) => SimulationScreen(
        controller: guest!.controller,
        repository: widget.repository,
        sound: widget.sound,
        guest: guest,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) => GlassScaffold(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Glass(
                padding: const EdgeInsets.all(26),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  const Text('Join as resident', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  const Text('Enter the room code shown on the moderator\'s screen.',
                      style: TextStyle(fontSize: 16, height: 1.4, color: Palette.muted)),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _code,
                    autofocus: widget.code == null,
                    textAlign: TextAlign.center,
                    textCapitalization: TextCapitalization.characters,
                    autocorrect: false,
                    onSubmitted: (_) => _join(),
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: 8),
                    decoration: InputDecoration(
                      labelText: 'Room code',
                      filled: true,
                      fillColor: const Color(0xB3FFFFFF),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!, style: const TextStyle(color: Palette.danger, fontSize: 15, height: 1.4)),
                  ],
                  const SizedBox(height: 20),
                  GlassButton(
                    label: _joining ? 'Joining' : 'Join',
                    icon: Icons.login_rounded,
                    tint: Palette.primary,
                    onTap: _join,
                  ),
                  const SizedBox(height: 10),
                  TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Back')),
                ]),
              ),
            ),
          ),
        ),
      );
}
