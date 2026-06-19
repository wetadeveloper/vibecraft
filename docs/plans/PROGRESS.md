# vibecraft — Progress Tracker

> Tek gerçek kaynak. `✅ bitti · 🚧 devam · ⬜ başlanmadı`. Her görev sonunda güncelle.
> Son güncelleme: 2026-06-19 (K14.3 deep-link viewer `/s/:id` + K15 dailyChallenge onSchedule + Home "Günün teması" kartı; kod tamam — functions lint/build temiz, flutter analyze temiz, flutter test 77/77 yeşil)

## Genel durum

| Faz | Plan | Durum | İlerleme |
|-----|------|-------|----------|
| K1 | [Foundation](01-foundation.md) | ✅ | 6/6 |
| K2 | [Firebase](02-firebase.md) | ✅ | 4/4 |
| K3 | [Auth · Profil](03-auth-profile.md) | ✅ | 4/4 |
| K4 | [Onboarding · Splash](04-onboarding-splash.md) | ✅ | 3/3 |
| K5 | [Çekirdek Motor](05-core-engine.md) | ✅ | 4/4 |
| K6 | [Üretim Pipeline (mock)](06-generation-pipeline.md) | ✅ | 4/4 |
| K7 | [Ana Sayfa + Shell](07-home-shell.md) | ✅ | 6/6 |
| K8 | [Kütüphane · Profil](08-library-profile.md) | ✅ | 3/3 |
| K9 | [Push (FCM)](09-push-fcm.md) | ✅ | 2/2 |
| T3 | [Paywall](10-paywall.md) | ✅ | 4/4 |
| K12 | [Abonelik Çekirdeği](../PLAN-backend-features.md) | 🚧 | 4/4 kod · cihaz E2E sende |
| K14 | [Sosyal: Favori + Paylaşım](../PLAN-backend-features.md) | 🚧 | 3/3 kod · cihaz E2E sende |
| K15 | [dailyChallenge](../PLAN-backend-features.md) | 🚧 | 2/2 kod · Blaze deploy + cron E2E sende |

**Demo-kritik yol (öncelik):** K1 ▸ K4 ▸ K5 ▸ K6(mock) ▸ **K7** ▸ K10(paywall) → sonra K2/K3/K9 (Firebase).

---

## Görev kırılımı

### K1 — Foundation · ✅ 6/6
- [x] `VibeColors` tema token'ları (light + dark, design-system birebir)
- [x] Tipografi: Bricolage Grotesque + Hanken Grotesk (TR glyph)
- [x] l10n string seti (home/nav/mood/splash/profile) tr+en + `gen-l10n`
- [x] go_router: `/` → gerçek `SplashScreen`; redirect splash'ı muaf tutar. `/home` placeholder
      (MainShell bağlanması K7'ye ertelendi)
- [x] `pubspec.yaml` ad `my_app → vibecraft` (3 import dosyası), applicationId/bundle `com.vibecraft.app`
- [x] README: kurulum + çalıştırma güncel

> ¹ Çözüldü: K7'de 4 sekme ekranı (Home/Create/Library/Profile) eklendi, `MainShell` router'a bağlandı.
> `flutter analyze` → **No issues found** · `flutter test` yeşil.

### K2 — Firebase · ✅ 4/4
- [x] Domain entity'leri (`Profile`, `Generation`, `Mood`, `GenerationStatus`) — Equatable
- [x] FlutterFire paketleri + `firebase_options.dart` (emulator-first `demo-vibecraft`; bulut projesi ertelendi)
- [x] `firestore.rules` (PLAN §2 birebir) + indexes + `functions/` TS (startGeneration/processor/onUserCreate
      + FCM & token stub'ları) + emulator suite (auth/firestore/functions)
- [x] Firebase repo impl'leri (`Firestore{Profile,Generation}Repository`) + mappers; DI swap `Env.useFirebase`
      flag'i, `StudioCubit` arayüzlere çözüldü; E2E emulator smoke testi geçti

> Not: `onUserCreate` (auth trigger ile profil seed) ve provisional `signInAnonymously` Plan 02'de
> emulator'ı uçtan uca çalışır kılmak için eklendi; **K3** bunları (locale/displayName, splash akışı,
> FCM izni, `setFcmToken`) formalize eder.

### K3 — Auth · Profil · Push Token · ✅ 4/4
- [x] Onboarding-görüldü flag'i + router redirect (SharedPreferences)
- [x] `AuthCubit` splash'ta `signInAnonymously` (provisional sign-in main'den kaldırıldı) +
      `onUserCreate` → `profiles/{uid}` (3 kredi); locale cihazdan `setLocale` callable ile
- [x] FCM izin akışı (`maybePromptForPush`, ilk üretimden önce gerekçeli dialog) + `setFcmToken`
      callable + `onTokenRefresh`; demo yolunda `NoopPushService`
- [x] `AuthRepository`/`PushService` (Firebase + Mock/Noop) impl'leri + DI swap; `auth_cubit_test`
      ve `splash_redirect_test` yeşil

> Profil ek: "Tanıtımı sıfırla" ayarı (Profil → Genel) — `onboardingCompleted` flag'ini temizleyip
> kullanıcıyı router gate üzerinden onboarding'e geri yollar.

### K4 — Onboarding · Splash · ✅ 3/3
- [x] Onboarding (2 sayfa, PageView, indicator, spectrum hero) — *önceden mevcuttu*
- [x] Splash ekranı (logo + waveform karesi + indeterminate bar + redirect)
- [x] Widget testleri (sayfa geçişi + "Başla"/"Atla" flag yazımı + splash redirect)

### K5 — Çekirdek Motor (saf Dart) · ✅ 4/4
- [x] Kredi kuralları (düş/iade) — `MockProfileRepository` + Profile entity
- [x] `PromptValidator` (boş/çok kısa reddi)
- [x] `CoverSeed`: hash(prompt+mood) → deterministik 2 renk + waveform fazı
- [x] Kapsamlı unit testler (`test/domain/`, 20 test; cover_seed + mock repo %100 kapsam)

### K6 — Üretim Akışı + Simüle Pipeline · ✅ 4/4
- [x] `MockGenerationRepository.startGeneration`: validate → kredi düş → queued
- [x] Simüle generator: queued → processing → ready (deterministik title/duration/track)
- [x] `StudioCubit`: canlı stream → durum makinesi (PLAN §1.2); iyimser UI feedback
- [x] Hata yolu (failed + kredi iade, enjekte edilebilir `failWhen`) + state machine testleri
      (`fake_async`; repo pipeline + StudioCubit fold, 10 test)

### K7 — Detaylı Ana Sayfa + Mini Oynatıcı · ✅ 6/6
- [x] `MainShell` 4-sekme bottom-nav (IndexedStack) + kalıcı `MiniPlayer` (router'a bağlandı)
- [x] `PlayerCubit` (simüle oynatma) + mini oynatıcı UI
- [x] Marka widget'ları: `VibeLogoMark`, `ProceduralCover` (CustomPainter)
- [x] **Ana Sayfa** (`home/home_screen.dart`): selamlama+kredi rozeti, prompt kartı, mood chip'leri,
      "Üretimlerin" yatay liste, "İlham"; durumlar: boş / dolu / üretiliyor / kredi-bitti (upsell)
- [x] Home alt-widget'ları (`home/widgets/home_widgets.dart`): CreditBadge, PromptComposer, MoodChips,
      GenerationCard (ready/composing/failed), InspirationRow, UpsellCard, SectionHeader
- [x] Create / Library / Profile sekmeleri (sade ama gerçek içerik)

### K8 — Kütüphane · Profil · ✅ 3/3
- [x] Kütüphane (`library/library_screen.dart`): ready üretimler (grid) + oynatma + mood filtresi + boş durum
- [x] Profil (`profile/profile_screen.dart`): kredi/üretim rozetleri, tema (light/dark/system) + dil (tr/en) anahtarı
- [x] displayName düzenleme (`updateDisplayName` mock + Firestore `setDisplayName` callable +
      `renameProfile`) + testler (mock repo, studio fold, library grid/filter/empty, profile edit)

### K9 — Push Hattı (FCM) · ✅ 2/2
- [x] `onGenerationStatusChange` trigger → `profiles.fcmToken` + locale metni (TR/EN) → FCM;
      günlük 5 limit `profiles.pushQuota {day, count}` sayacıyla (transaction rezerve), aşım sessiz log
- [x] İstemci: `PushService` mesaj stream'leri + `PushListener` (foreground SnackBar / tap → player);
      `StudioCubit.generationById` ile tıklanan üretim oynatıcıya yüklenir; demo'da `NoopPushService`

### T3 — Paywall ("Pro'ya Geç") · ✅ 4/4
- [x] Tasarım: `docs/design/project/paywall.dc.html` (4 çerçeve: ana / kredi paketi / onay / dark)
- [x] l10n: paywall string'leri (değer maddeleri, plan/fiyat etiketleri, CTA, onay) tr+en
- [x] Paywall ekranı (`presentation/paywall/paywall_screen.dart`): `_FlowWave` başlık + 4 değer
      maddesi + sekme + plan kartları (Aylık ₺149 / Yıllık ₺89, "EN POPÜLER") + kredi paketi
      (10/30, "EN AVANTAJLI") + "Pro'ya Geç" CTA + onay (Pro aktif / Kredilerin hazır) + dark
- [x] Akış: Home kredi-bitti `UpsellCard`/rozet → `PaywallScreen` (fullscreen); mock yükseltme
      `StudioCubit.goPro`/`addCredits` → `Profile.isPro`/bakiye; kapat her zaman açık. Firebase için
      `goPro`/`addCredits` callable + `profiles.isPro`. Testler: paywall widget (3) + mock repo (2)

### K12 — Abonelik Çekirdeği · 🚧 4/4 kod (cihaz/emülatör E2E sende)
- [x] **K12.1** Süreli Pro: `Profile.proExpiresAt` + `isPro` getter (flag && süresi geçmemiş);
      mapper `proExpiresAt` okur, `onUserCreate` seed `proExpiresAt:null`. Süresi geçen Pro client'ta
      anında non-Pro (cron'u beklemez). `test/domain/profile_test.dart` (8 test)
- [x] **K12.2** `expireSubscriptions` (v2 `onSchedule`, günlük 03:00 Europe/Istanbul): `isPro==true &&
      proExpiresAt<now` → batch `isPro=false` (idempotent, 450'lik batch). `firestore.indexes.json`'a
      `profiles (isPro, proExpiresAt)` composite index. **Blaze (Cloud Scheduler) gerektirir**
- [x] **K12.3** `redeemPromoCode` (callable, transaction): `promoCodes/{CODE}` var/aktif/limit/süre +
      `profiles/{uid}/redeemedCodes/{code}` ile per-user-once → kredi ekle / `proExpiresAt` uzat (stack).
      Hata kodları: `not-found`, `failed-precondition`, `invalid-argument`. Mock impl + 5 test
- [x] **K12.4** `firestore.rules`: `promoCodes` + `redeemedCodes` client deny-all; Paywall'da collapse'lı
      promo alanı (`_PromoSection`) → `StudioCubit.redeemPromoCode` → başarıda success ekranı, hatada
      yerelleştirilmiş SnackBar. `PromoReward`/`PromoException` domain tipleri; l10n tr+en
- [ ] **Kalan (sende):** Blaze + `firebase deploy`; `promoCodes/{CODE}` dokümanı; emülatör/cihazda
      `redeemPromoCode` + `expireSubscriptions` (functions:shell) E2E doğrulaması

### K14 — Sosyal: Favori + Paylaşım · 🚧 3/3 kod (cihaz E2E sende)
- [x] **K14.1** `toggleFavorite` (callable, transaction): sahiplik kontrolü → `generations/{id}.favorite`
      flip; `permission-denied`/`not-found`. `Generation.favorite` alanı + mapper; firestore/mock impl;
      `StudioCubit.toggleFavorite` (canlı stream kalbi günceller). 2 mock test
- [x] **K14.2** `shareGeneration` (callable, transaction): sahip + `status==ready` → public `shared/{shareId}`
      dokümanı (ownerUid/title/mood/coverSeed/trackUrl/durationSec), idempotent (`shareId` generation'a
      yazılır) → `https://vibecraft.app/s/{id}` linki. `firestore.rules` `shared` read:true/write:false.
      UI: kart üstünde kalp + paylaş; paylaş → link panoya kopyalanır + SnackBar. l10n tr+en. 2 mock test
- [x] **K14.3** go_router `/s/:id` public görüntüleme ekranı (`SharedTrackScreen`, redirect muaf) +
      auth'suz `SharedRepository` (firestore + mock) + `toSharedTrack` mapper; DI iki backend'e kayıtlı;
      l10n tr+en. ⚠️ Gerçek seste (K16) `shared.trackUrl` Storage signed URL şart; gerçek deep-link
      domain/app-link (universal/app links) config henüz yok — link şu an uygulama-içi rota
- [ ] **Kalan (sende):** Blaze + `firebase deploy --only functions,firestore:rules`; emülatör/cihazda
      favori toggle + paylaşım `shared/{id}` oluşumu E2E; `/s/:id` linkini çıkış yapmış 3. cihazda açma testi

### K15 — dailyChallenge · 🚧 2/2 kod (Blaze deploy + cron E2E sende)
- [x] **K15.1** `dailyChallenge` (`onSchedule`, **UTC** `Etc/UTC` 00:10) → `challenges/{YYYY-MM-DD}`
      (`date`/`theme`/`mood`/`title{tr,en}`/`prompt{tr,en}`). `CHALLENGE_POOL` 8 tema · 5 mood; UTC-gün
      indeksiyle deterministik rotasyon (idempotent — aynı gün aynı doc). `firestore.rules`
      `challenges/{date}` read: auth!=null / write:false
- [x] **K15.2** `Challenge` entity (locale-çözümlü title/prompt) + `ChallengeRepository` (firestore + mock)
      + `toChallenge` mapper; Home `DailyChallengeCard` (FutureBuilder; challenge yoksa gizlenir; dokun →
      composer prompt'unu `_fillPrompt` ile doldurur); DI iki backend'e kayıtlı; l10n tr+en. 5 test eklendi
- [ ] **Kalan (sende):** Blaze + `firebase deploy --only functions,firestore:rules`; emülatörde
      `dailyChallenge` manuel tetik (functions:shell) → bugünün dokümanı → Home kartı E2E

---

## Notlar / borçlar
- **Mock → Firebase geçişi:** `lib/data/repositories/mock_*` dosyaları `domain/repositories`
  arayüzlerini uygular; Firebase impl'leri aynı arayüzü uygulayıp DI'da swap edilecek (K2/K3/K6).
- **Mini oynatıcı:** Şu an simüle (Timer). `just_audio` entegrasyonu `PlayerCubit` içinde
  lokalize bir değişiklik (K7 sonrası / Firebase sonrası).
- **Demo seed:** Home zengin "dolu" durumda açılsın diye 2/3 kredi + 1 hazır parça enjekte edilir
  (`injection_container`). Gerçek yeni kullanıcı 3/3 + boş başlar.
