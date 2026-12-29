import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase credentials are passed at build time so nothing is hard-coded:
///
///   fvm flutter run --dart-define-from-file=env.json
///
/// where `env.json` (git-ignored) contains SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY.
abstract final class SupabaseConfig {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const publishableKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;

  /// True once Supabase is initialised and a user session exists.
  static bool isConnected = false;

  /// Last connection problem, shown in the UI.
  static String? error;

  static Future<void> init() async {
    if (!isConfigured) return;
    try {
      await Supabase.initialize(url: url, publishableKey: publishableKey);
      final auth = Supabase.instance.client.auth;
      // Until real accounts are added, each device gets an anonymous user so
      // row-level security can scope sessions to it.
      if (auth.currentSession == null) {
        // A slow or paused project must not keep the app from opening.
        await auth.signInAnonymously().timeout(const Duration(seconds: 8));
      }
      isConnected = auth.currentSession != null;
    } catch (e) {
      error = '$e';
      debugPrint('Supabase unavailable, running in demo mode: $e');
    }
  }
}
