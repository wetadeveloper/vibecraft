# Plan 01 — Foundation (K1: İskelet · Tema · l10n · Rotalar)

> MASTER_PLAN: K1. Amaç: derlenen, tema-geçişli, l10n'li, navigasyonu çalışan iskelet.
> Durum özeti → [PROGRESS.md](PROGRESS.md#k1--foundation--46)

## Kapsam
Tasarım token'larından tema, tipografi, lokalizasyon ve `go_router` rota iskeleti.
Katman yapısı: `domain / data / presentation` + `core`.

## Görevler
- [x] **Tema token'ları** — `lib/core/theme/vibe_colors.dart`: `VibeColors` ThemeExtension
      (light + dark), `docs/design/project/design-system.dc.html` ile birebir semantik token'lar
      (`bg, surface, surface2, primary, onPrimary, text, textMuted, border, success, danger, wave`).
- [x] **Tipografi** — `app_theme.dart`: Bricolage Grotesque (display) + Hanken Grotesk (text),
      tam Türkçe glyph; ColorScheme token'lara hizalı; `context.vibe` getter.
- [x] **l10n** — `app_tr.arb` / `app_en.arb` genişletildi (home/nav/mood/splash/profile);
      `flutter gen-l10n` üretildi.
- [x] **Rotalar** — `app_router.dart`: `/` artık gerçek `SplashScreen`; redirect splash'ı
      muaf tutar (marka anı görünür), onboarding-flag mantığı korunur. `/home` **placeholder**
      kalır — `MainShell` bağlanması K7'ye ertelendi (sekme ekranları orada doğar).
- [x] **Kimlik/isim** — `pubspec.yaml` `name: vibecraft`; tüm `package:my_app/...` importları
      `package:vibecraft/...` oldu (3 dosya). applicationId/bundle `com.vibecraft.app`
      (Android `build.gradle.kts` + iOS `project.pbxproj`). Android `namespace` (`com.vibecraft.vibecraft`)
      Kotlin paket yolu bozulmasın diye değişmedi — yalnız applicationId güncellendi.
- [x] **README** — kurulum + çalıştırma (Flutter 3.38.x, `gen-l10n`, mock backend notu) yazıldı.

## Kabul (MASTER_PLAN K1)
- Derleme + light/dark tema geçişi + `flutter analyze` temiz.
- Navigasyon: splash → onboarding/home çalışır.

> ⚠️ **Açık borç (K7):** `flutter analyze` şu an temiz değil — `presentation/shell/main_shell.dart`
> henüz olmayan 4 sekme ekranını (`home/create/library/profile_screen.dart`) import ediyor (13 hata).
> Bu K7 işidir; ekranlar K7'de gelince analyze temizlenir. K1 görevlerinin kendisi tamamlandı,
> `flutter test` yeşil.

## Bağımlı dosyalar
`core/theme/*`, `core/extensions/context_extensions.dart`, `l10n/*`, `core/routes/app_router.dart`.
