# vibecraft

Prompt-driven music vibe generator. Describe a mood, get a generated cover + track.

## Demo

<!--
  Bu satırı GitHub üzerinde README'yi düzenlerken videonla değiştir:
  1. github.com'da bu dosyada "Edit" → düzenleyiciyi aç
  2. Kaydettiğin .mp4 / .mov dosyasını aşağıdaki yorumun olduğu yere SÜRÜKLE-BIRAK
  3. GitHub otomatik olarak şuna benzer bir satır ekler (oynatıcı README'de gömülü görünür):
     https://github.com/user-attachments/assets/xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
  4. Bu yorum bloğunu silebilirsin.
-->

> 🎬 _Demo videosu buraya eklenecek._

## Architecture

Built with Flutter using Clean Architecture (`domain / data / presentation` + `core`),
`flutter_bloc` for state, `go_router` for navigation, and `get_it` for DI.

The app ships with **two interchangeable backends** behind the `domain/repositories`
interfaces, selected at build time via the `USE_FIREBASE` flag:

- **Mock (default)** — in-memory repositories (`lib/data/repositories/mock_*`). Runs the
  full app end-to-end with no Firebase, no network, no env vars. This is the demo-critical path.
- **Firebase** — Firestore + Cloud Functions implementations (`lib/data/repositories/firestore_*`,
  `firebase_auth_repository.dart`) plus the TypeScript backend in [functions/](functions/),
  [firestore.rules](firestore.rules) and [firestore.indexes.json](firestore.indexes.json).
  Emulator-first; see [Run against Firebase](#run-against-firebase).

## Requirements

- Flutter **3.38.x** (stable channel), Dart SDK `^3.8.1`
- Xcode (iOS) / Android SDK (Android) for device/emulator runs
- For the Firebase path: Node.js 18+ and the Firebase CLI (`npm i -g firebase-tools`)

Check your version:

```bash
flutter --version
```

## Setup

```bash
flutter pub get          # fetch dependencies
flutter gen-l10n         # generate localizations (tr + en) from lib/l10n/*.arb
```

### Firebase config

The Firebase config files are **not** committed (they hold project keys). Copy the
templates and fill them with your own Firebase project values — or run
`flutterfire configure` to regenerate `lib/firebase_options.dart`:

```bash
cp lib/firebase_options.dart.example          lib/firebase_options.dart
cp android/app/google-services.json.example   android/app/google-services.json
cp ios/Runner/GoogleService-Info.plist.example ios/Runner/GoogleService-Info.plist
```

For the **mock backend** (default), the placeholder `demo-*` values are enough — no
real Firebase project is required.

`flutter gen-l10n` is also run automatically by `flutter run` (pubspec has `generate: true`),
but run it manually after editing any `app_*.arb` file.

## Run (mock backend — default)

```bash
flutter run              # on the selected device/emulator
```

No backend or environment variables are required — the mock repositories provide a seeded
"full" state (2/3 credits + a ready track) for demos. A fresh user starts at 3/3 credits, empty.

## Run against Firebase

The Firebase backend is **emulator-first**. Start the Local Emulator Suite, then run the app
with `USE_FIREBASE=true`:

```bash
# 1. Build & start the emulators (auth :9099, firestore :8080, functions :5001, UI :4000)
cd functions && npm install && npm run serve

# 2. In another terminal, run the app pointed at the emulator
flutter run --dart-define=USE_FIREBASE=true
```

On an Android emulator, the host loopback is `10.0.2.2` instead of `127.0.0.1`:

```bash
flutter run --dart-define=USE_FIREBASE=true --dart-define=FIREBASE_EMULATOR_HOST=10.0.2.2
```

To target the real cloud project instead of the emulator, add
`--dart-define=USE_FIREBASE_EMULATOR=false`. Functions deploy with `firebase deploy`
(scheduled functions such as `expireSubscriptions` / `dailyChallenge` require the Blaze plan).
See [docs/cloud-functions.md](docs/cloud-functions.md) for the callable/trigger reference.

## Verify

```bash
flutter analyze                       # static analysis — must be clean
flutter test                          # unit/widget tests
npm --prefix functions run lint       # TypeScript type-check (functions)
```

## App identity

- Dart package: `vibecraft`
- Application ID / iOS bundle: `com.vibecraft.app`

## Project layout

```
lib/
  config/        Env flags (USE_FIREBASE, emulator host/ports)
  core/          theme, routing, DI, network, storage, l10n glue
  domain/        entities, repository interfaces, pure-Dart services
  data/          repository implementations (mock_* and firestore_*)
  presentation/  screens, cubits, shared widgets
functions/       Cloud Functions (TypeScript): callables, triggers, scheduled jobs
firestore.rules  security rules · firestore.indexes.json  composite indexes
docs/plans/      phased delivery plan (K1…) + PROGRESS.md (single source of truth)
docs/            cloud-functions.md reference, design specs
```

See [docs/plans/PROGRESS.md](docs/plans/PROGRESS.md) for status across all phases.
