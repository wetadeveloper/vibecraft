# Plan 04 — Onboarding · Splash (K4)

> MASTER_PLAN: K4 + §1.3 (ekran 1-3) + `docs/design/project/screens.dc.html`.
> Durum → [PROGRESS.md](PROGRESS.md#k4--onboarding--splash--23)

## Görevler
- [x] **Onboarding** — `presentation/onboarding/`: 2 sayfa PageView, indicator,
      `SpectrumWaveform` hero, aurora arka plan, "Atla/Devam/Başla" CTA. *(önceden mevcuttu)*
- [x] **Splash** — `presentation/splash/splash_screen.dart`: ringed `VibeLogoMark` + wordmark +
      tagline + durağan spectrum karesi + alt indeterminate bar; süre sonunda flag'e göre redirect.
- [x] **Testler** — widget testleri: sayfa geçişi + "Başla"/"Atla" → flag yazımı
      (`onboarding_screen_test.dart`), splash redirect görülmedi→onboarding / görüldü→home
      (`splash_redirect_test.dart`).

## Kabul (MASTER_PLAN K4)
- İlk açılış → onboarding → home; ikinci açılış → doğrudan home.

## Tasarım notu
Onboarding mevcut implementasyonda **dark, immersive aurora** treatment kullanıyor; bu, ana
uygulamanın light-first temasından bilinçli olarak ayrışan bir "marka anı". Splash ise tema
token'larına (light/dark) saygılı.
