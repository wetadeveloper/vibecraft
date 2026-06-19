# Plan 02 — Firebase (K2: Kurulum · Firestore Şema · Kurallar)

> MASTER_PLAN: K2 + §2, §3. Amaç: mock repository'lerin arkasını gerçek Firebase ile doldurmak.
> Durum → [PROGRESS.md](PROGRESS.md#k2--firebase--14) · Önkoşul: [Plan 01](01-foundation.md).

## Kapsam
İstemci domain'i hazır; bu faz **veri katmanını** Firebase'e bağlar. UI değişmez —
sadece DI'da `Mock*Repository` yerine `Firestore*Repository` register edilir.

## Görevler
- [x] **Domain entity'leri** — `Profile`, `Generation`, `Mood`, `GenerationStatus`
      (`lib/domain/entities/*`). *Not: freezed yerine Equatable; demo için yeterli.*
- [x] **FlutterFire** — paketler eklendi (`firebase_core, firebase_auth, cloud_firestore,
      cloud_functions, firebase_messaging`). `firebase_options.dart` **emulator-first**: `demo-vibecraft`
      placeholder (bulut projesi ertelendi; `flutterfire configure` çıktısıyla birebir değiştirilebilir).
- [x] **Firestore kuralları** — `firestore.rules` MASTER_PLAN §2 birebir
      (profiles + generations sadece sahibi okur; tüm yazma Functions üzerinden). `firestore.indexes.json`:
      `generations (uid, createdAt desc)` bileşik indeks.
- [x] **Functions iskeleti + emulator** — `functions/` (TypeScript, derleniyor); `firebase.json`
      emulator suite (auth 9099, firestore 8080, functions 5001). `main.dart` flag arkasında
      `Firebase.initializeApp` + emulator bağlama + provisional `signInAnonymously` (K3 formalize eder).
      Fonksiyonlar: `startGeneration` (callable, kredi düş + queued doc), `onGenerationCreated`
      (faux processor → ready), `onUserCreate` (profil seed, 3 kredi). Stub: `onGenerationStatusChange`
      (FCM → K9), `setFcmToken` (→ K3/K9).
- [x] **Repository impl** — `FirestoreProfileRepository`, `FirestoreGenerationRepository`
      (aynı `domain/repositories` arayüzleri) + `firestore_mappers.dart`. DI swap `Env.useFirebase`
      flag'i ile; `StudioCubit` somut Mock tiplerinden arayüzlere çözüldü.

## Kabul (MASTER_PLAN K2)
- [x] Emulator ayağa kalkar; kurallar dokümante; `flutter analyze` (Firebase tarafı) temiz.¹
- [x] Mock → Firestore geçişi yalnız DI değişikliğiyle (`--dart-define=USE_FIREBASE=true`).
- [x] E2E emulator smoke testi geçti: anon giriş → profil seed (3 kredi) → `startGeneration`
      → kredi 3→2, `totalCreations` 0→1, generation `queued→processing→ready`.

> ¹ `flutter analyze`'daki 13 hata K7'nin eksik `main_shell` sekme ekranlarından (PROGRESS K1 dipnotu);
> Plan 02 dosyaları sıfır yeni uyarı/hata üretir. `USE_FIREBASE=false` (varsayılan) demo yolu mock'la çalışmaya devam eder.

## Çalıştırma (emulator)
```bash
firebase emulators:start --only auth,firestore,functions   # functions/ build: npm --prefix functions run build
flutter run --dart-define=USE_FIREBASE=true                  # Android emülatör: --dart-define=FIREBASE_EMULATOR_HOST=10.0.2.2
```

## Veri modeli (referans)
`profiles/{uid}`: displayName, locale, credits(3), totalCreations(0), fcmToken, createdAt.
`generations/{id}`: uid, prompt, mood, status, trackUrl, coverSeed, durationSec, error, createdAt/updatedAt.
