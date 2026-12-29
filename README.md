# OT Simulation

Moderator console for operating theatre crisis simulation. Flutter (Web + iOS), Supabase backend.

Scenarios live in `lib/core/simulation/` and are listed in `scenarios.dart`: *High-Speed Car Crash* (three
steps) and *Trauma Massive Hemorrhage* (60-minute timeline with two courses). The second is transcribed from `Trauma_Scenario_10min_Timeline.pdf`
into `trauma_scenario.dart`. For simulation teaching only.

**Live app:** https://r7alsabqi.github.io/ot_simulation/ (republished on every push to `main`; its Supabase settings are
the repository variables `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY`)

## Setup

Flutter is pinned with [fvm](https://fvm.app) (`.fvmrc`, 3.50.1).

```bash
fvm install
fvm flutter pub get
fvm flutter test
fvm flutter run -d chrome
```

### Supabase

Without `env.json` the app runs in demo mode and keeps sessions in memory only.

1. Copy `env.example.json` to `env.json` (git-ignored) and fill in the project URL and publishable key.
2. Enable anonymous sign-ins in the project's Auth settings.
3. Apply `supabase/migrations/*.sql`.
4. Run with `fvm flutter run -d chrome --dart-define-from-file=env.json`.

### Two devices

In a running case, **Connect resident screen** opens a room with a 6-character code and a QR link
(`?room=CODE`). The resident's device joins with it and only follows: the database lets nobody but the
moderator who opened the room change it. Needs Supabase (`lib/core/live/`).

### iOS

Needs full Xcode: `fvm flutter run -d ios`.
