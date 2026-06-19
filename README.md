# vibecraft

Prompt tabanlı müzik vibe üreticisi. Bir ruh hali tarif et, sana üretilmiş bir kapak + parça versin.

## Demo


https://github.com/user-attachments/assets/2cf74a15-308e-44ed-98c4-952dc2948fae



## Mimari

Flutter ile Clean Architecture (`domain / data / presentation` + `core`) kullanılarak
geliştirildi; durum yönetimi için `flutter_bloc`, navigasyon için `go_router`, bağımlılık
enjeksiyonu için `get_it`.

Uygulama, `domain/repositories` arayüzlerinin arkasında **birbirinin yerine geçebilen iki
backend** ile gelir; hangisinin kullanılacağı derleme anında `USE_FIREBASE` bayrağıyla seçilir:

- **Mock (varsayılan)** — bellek içi repository'ler (`lib/data/repositories/mock_*`).
  Firebase, ağ ya da ortam değişkeni olmadan uygulamayı uçtan uca çalıştırır. Demo için
  kritik olan yol budur.
- **Firebase** — Firestore + Cloud Functions implementasyonları (`lib/data/repositories/firestore_*`,
  `firebase_auth_repository.dart`) ve [functions/](functions/) içindeki TypeScript backend'i,
  [firestore.rules](firestore.rules) ve [firestore.indexes.json](firestore.indexes.json).
  Emülatör öncelikli; bkz. [Firebase ile çalıştırma](#firebase-ile-çalıştırma).

## Gereksinimler

- Flutter **3.38.x** (stable kanal), Dart SDK `^3.8.1`
- Cihaz/emülatör çalıştırmaları için Xcode (iOS) / Android SDK (Android)
- Firebase yolu için: Node.js 18+ ve Firebase CLI (`npm i -g firebase-tools`)

Sürümünü kontrol et:

```bash
flutter --version
```

## Kurulum

```bash
flutter pub get          # bağımlılıkları indir
flutter gen-l10n         # lib/l10n/*.arb dosyalarından çevirileri (tr + en) üret
```

### Firebase yapılandırması

Firebase yapılandırma dosyaları repoya **dahil edilmez** (proje anahtarlarını içerirler).
Şablonları kopyalayıp kendi Firebase projenin değerleriyle doldur — ya da
`lib/firebase_options.dart` dosyasını yeniden üretmek için `flutterfire configure` çalıştır:

```bash
cp lib/firebase_options.dart.example          lib/firebase_options.dart
cp android/app/google-services.json.example   android/app/google-services.json
cp ios/Runner/GoogleService-Info.plist.example ios/Runner/GoogleService-Info.plist
```

**Mock backend** (varsayılan) için `demo-*` örnek değerleri yeterlidir — gerçek bir Firebase
projesine gerek yoktur.

`flutter gen-l10n`, `flutter run` ile otomatik olarak da çalışır (pubspec'te `generate: true`
var), fakat herhangi bir `app_*.arb` dosyasını düzenledikten sonra elle çalıştır.

## Çalıştırma (mock backend — varsayılan)

```bash
flutter run              # seçili cihaz/emülatörde
```

Backend ya da ortam değişkeni gerekmez — mock repository'ler demolar için hazır "dolu" bir
durum sağlar (2/3 kredi + hazır bir parça). Yeni bir kullanıcı 3/3 kredi ile boş başlar.

## Firebase ile çalıştırma

Firebase backend'i **emülatör önceliklidir**. Önce Local Emulator Suite'i başlat, ardından
uygulamayı `USE_FIREBASE=true` ile çalıştır:

```bash
# 1. Emülatörleri derle ve başlat (auth :9099, firestore :8080, functions :5001, UI :4000)
cd functions && npm install && npm run serve

# 2. Başka bir terminalde uygulamayı emülatöre yönlendirerek çalıştır
flutter run --dart-define=USE_FIREBASE=true
```

Android emülatöründe host loopback adresi `127.0.0.1` yerine `10.0.2.2`'dir:

```bash
flutter run --dart-define=USE_FIREBASE=true --dart-define=FIREBASE_EMULATOR_HOST=10.0.2.2
```

Emülatör yerine gerçek cloud projesini hedeflemek için `--dart-define=USE_FIREBASE_EMULATOR=false`
ekle. Functions, `firebase deploy` ile dağıtılır (`expireSubscriptions` / `dailyChallenge` gibi
zamanlanmış fonksiyonlar Blaze planı gerektirir). Callable/trigger referansı için
[docs/cloud-functions.md](docs/cloud-functions.md) dosyasına bak.

## Doğrulama

```bash
flutter analyze                       # statik analiz — temiz olmalı
flutter test                          # birim/widget testleri
npm --prefix functions run lint       # TypeScript tip kontrolü (functions)
```

## Uygulama kimliği

- Dart paketi: `vibecraft`
- Application ID / iOS bundle: `com.vibecraft.app`

## Proje yapısı

```
lib/
  config/        Ortam bayrakları (USE_FIREBASE, emülatör host/portları)
  core/          tema, yönlendirme, DI, network, storage, l10n bağlayıcıları
  domain/        entity'ler, repository arayüzleri, saf Dart servisleri
  data/          repository implementasyonları (mock_* ve firestore_*)
  presentation/  ekranlar, cubit'ler, ortak widget'lar
functions/       Cloud Functions (TypeScript): callable'lar, trigger'lar, zamanlanmış işler
firestore.rules  güvenlik kuralları · firestore.indexes.json  bileşik indeksler
docs/plans/      fazlı teslim planı (K1…) + PROGRESS.md (tek doğruluk kaynağı)
docs/            cloud-functions.md referansı, tasarım dokümanları
```

Tüm fazlardaki durum için [docs/plans/PROGRESS.md](docs/plans/PROGRESS.md) dosyasına bak.
