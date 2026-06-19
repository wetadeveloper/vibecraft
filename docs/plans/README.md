# vibecraft — Uygulama Planları

Bu klasör, [MASTER_PLAN.md](../../MASTER_PLAN.md) "anayasasını" hayata geçiren
**çalışılabilir plan dosyalarıdır**. Her dosya MASTER_PLAN'daki bir `K` promptuna
(faza) karşılık gelir; sırayla ilerleriz. Çelişki olursa MASTER_PLAN kazanır.

## Tek bakışta durum → [PROGRESS.md](PROGRESS.md)
İlerlemeyi **tek yerden** takip ederiz: [PROGRESS.md](PROGRESS.md) tüm fazların
görev-kutucuklarını ve yüzdesini tutar. Bir görevi bitirince hem ilgili faz
dosyasındaki kutucuğu hem PROGRESS.md'yi işaretleriz.

## Plan dosyaları (K-fazları)

| #  | Plan | MASTER_PLAN | Özet |
|----|------|-------------|------|
| 01 | [Foundation: iskelet · tema · l10n · rotalar](01-foundation.md) | K1 | Tema token'ları, tipografi, l10n, go_router |
| 02 | [Firebase: kurulum · Firestore · kurallar](02-firebase.md) | K2 | FlutterFire, şema, rules, functions iskeleti |
| 03 | [Anonim Auth · Profil · Push Token](03-auth-profile.md) | K3 | signInAnonymously, profil, FCM token |
| 04 | [Onboarding · Splash](04-onboarding-splash.md) | K4 | Splash + 2 sayfa onboarding + redirect |
| 05 | [Çekirdek Motor (saf Dart)](05-core-engine.md) | K5 | Kredi, validation, prosedürel kapak + testler |
| 06 | [Üretim Akışı + Simüle Pipeline](06-generation-pipeline.md) | K6 | startGeneration, durum makinesi, canlı dinleme |
| 07 | [Detaylı Ana Sayfa + Mini Oynatıcı + Shell](07-home-shell.md) | K7 | En gösterişli ekran, bottom-nav, tüm durumlar |
| 08 | [Kütüphane · Profil](08-library-profile.md) | K8 | Sade ama gerçek içerik |
| 09 | [Push Hattı (FCM)](09-push-fcm.md) | K9 | onGenerationStatusChange → bildirim |
| 10 | [Paywall — "Pro'ya Geç"](10-paywall.md) | T3 / §1.3-5 | Kredi bitince yükseltme ekranı + akış |

## Bu turun kararları (kullanıcıyla netleşti)
- **State yönetimi:** `flutter_bloc` + `get_it` (mevcut onboarding bu şekilde kurulu;
  Riverpod'a geçilmedi — MASTER_PLAN'dan bilinçli sapma, [PROGRESS.md](PROGRESS.md)'de not).
- **Backend:** Önce **mock** (in-memory repository + simüle pipeline). Firebase
  Plan 02-03'te bağlanır; UI sadece `domain/repositories` arayüzlerine bakar, impl değişir.
- **Tasarım kaynağı:** `docs/design/project/` (design-system + screens). Light-first
  sıcak krem palet + dark varyant. Token kaynağı = `lib/core/theme/vibe_colors.dart`.

## Çalışma ritmi
1. [PROGRESS.md](PROGRESS.md)'den sıradaki açık görevi seç.
2. İlgili faz dosyasını aç → görevi uygula.
3. Her görev sonunda: `dart format` + `flutter analyze` + (varsa) test temiz.
4. Kutucuğu hem faz dosyasında hem PROGRESS.md'de işaretle, yüzdeyi güncelle.
