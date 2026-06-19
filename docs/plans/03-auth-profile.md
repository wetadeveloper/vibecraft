# Plan 03 — Anonim Auth · Profil · Push Token (K3)

> MASTER_PLAN: K3. Login ekranı YOK; sessiz anonim oturum.
> Durum → [PROGRESS.md](PROGRESS.md#k3--auth--profil--push-token--14) · Önkoşul: [Plan 02](02-firebase.md).

## Görevler
- [x] **Onboarding gate** — SharedPreferences flag + router redirect (mevcut).
- [x] **Anonim oturum** — `AuthCubit` splash'ta `signInAnonymously` (provisional sign-in main'den
      kaldırıldı); `onUserCreate` (Auth trigger) `profiles/{uid}` oluşturur (displayName "Misafir",
      credits 3, createdAt). Locale cihazdan: oturum sonrası `setLocale` callable ile `profiles.locale`.
- [x] **FCM token** — `maybePromptForPush` izin akışı *ilk üretimden hemen önce* (gerekçeli dialog);
      token alınınca `setFcmToken` callable → `profiles.fcmToken`; `onTokenRefresh` dinlenir.
      Demo (mock) yolunda `NoopPushService` ile sessizce atlanır.
- [x] **State + test** — `AuthCubit` (+ `AuthRepository` Firebase/Mock impl); `PushService`
      (Firebase/Noop). Testler: `auth_cubit_test` (oturum/locale/hata) + `splash_redirect_test`
      (`splash → onboarding/home`). `flutter analyze` temiz, `flutter test` yeşil.

## Profil ek ayarı (bu fazda eklendi)
- Profil → **Genel** bölümünde "Tanıtımı sıfırla": onaylı dialog → `onboardingCompleted` flag'i
  temizler → router gate'i kullanıcıyı onboarding'e geri yollar (parça/kredi korunur).

## Kabul (MASTER_PLAN K3)
- Cihaz/emülatörde anonim oturum; `profiles` dokümanı + 3 kredi oluşur; `flutter analyze` temiz.

## Notlar
- Splash artık marka molasını (`_brandPause`) ve `AuthCubit` oturum çözümünü paralel bekler;
  ikisi de tamamlanınca onboarding/home'a yönlendirir.
- `StudioCubit`/`PlayerCubit`/`AuthCubit` app-genel; profil kaynağı `ProfileRepository`, oturum
  `AuthRepository`, push `PushService` arayüzü (hepsi DI'da `Env.useFirebase` ile swap).
- Locale yarış notu: `setLocale` istemciden oturum sonrası çağrılır; `onUserCreate` default `tr`
  seed eder. Emülatörde trigger hızlı; üretimde profil snapshot'ı bekleyip set etmek K9'da netleşir.
