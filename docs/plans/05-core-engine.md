# Plan 05 — Çekirdek Motor (K5: saf Dart, UI yok)

> MASTER_PLAN: K5 + §1.5, §1.6. **Framework importu yasak** (saf domain).
> Durum → [PROGRESS.md](PROGRESS.md#k5--çekirdek-motor-saf-dart--34)

## Görevler
- [x] **Kredi kuralları** — düş/iade saf mantık (`Profile.copyWith`, `MockProfileRepository`
      `spendCredit`/`refundCredit`/`markCreationSucceeded`).
- [x] **Prompt validation** — `domain/services/prompt_validator.dart` (boş/çok kısa reddi).
- [x] **Prosedürel kapak** — `domain/services/cover_seed.dart`: FNV-1a hash(prompt+mood) →
      deterministik 2 renk (HSL) + waveform fazı. Aynı girdi → aynı çıktı (yan etkisiz).
- [x] **Testler** — `test/domain/`: kredi düş/iade + tükenince `false` + `watch` yayını
      (`mock_profile_repository_test.dart`), validation uç durumlar (`prompt_validator_test.dart`),
      CoverSeed determinizmi/normalizasyon/farklı-girdi-farklı-renk (`cover_seed_test.dart`).
      Coverage: `cover_seed` + `mock_profile_repository` %100; `prompt_validator` yalnız
      kullanılamayan özel guard constructor'ı kapsam dışı (mantık satırı %100).

## Kabul (MASTER_PLAN K5)
- Testler yeşil; saf (yan etki yok); `dart:ui` dışında framework importu yok.

## Notlar
- `CoverSeed` yalnız `dart:ui`'nin `Color` value type'ını kullanır (çizim yok) — saf kalır.
- Çizim (`CustomPainter`) presentation katmanında: `ProceduralCover` (bkz. [Plan 07](07-home-shell.md)).
- Kredi düşme MASTER_PLAN'da **sunucuda** olmalı; mock'ta repository içinde, Firebase'de
  `startGeneration` Function'ında olacak (bkz. [Plan 06](06-generation-pipeline.md)).
