# Plan 06 — Üretim Akışı + Simüle Pipeline (K6)

> MASTER_PLAN: K6 + §1.2 durum makinesi + §1.5. Mock şimdi; Firebase Functions sonra.
> Durum → [PROGRESS.md](PROGRESS.md#k6--üretim-pipeline-mock--34)

## Durum makinesi (§1.2 birebir)
```
draft ─(Üret)→ queued ─(işçi alır)→ processing ─(başarı)→ ready (trackUrl, duration, cover)
                                          └─(hata/kredi yok)→ failed (+ kredi iade)
profile: her başarılı üretim → credits -=1 ; totalCreations +=1
```

## Görevler
- [x] **startGeneration (mock)** — `MockGenerationRepository`: validate → `spendCredit` →
      `generations` listesine `queued` ekle; jobId döndür.
- [x] **Simüle generator** — Timer ile queued → processing → ready; trackUrl mood havuzundan,
      title+duration coverSeed hash'inden deterministik. *(Gerçek API'ye geçiş: yalnız bu sınıfın içi.)*
- [x] **İstemci canlı dinleme** — `StudioCubit` iki stream'i (profil + generations) fold eder;
      `StudioState` PLAN §1.2'yi modeller (isGenerating, isEmpty, hasCredits, readyTracks).
- [x] **Hata yolu + testler** — `MockGenerationRepository._settle` artık `failed + refundCredit`
      dallanması içeriyor; tetikleyici enjekte edilebilir `failWhen` predicate'i (varsayılan: seed
      hash oranı ~1/5, deterministik). Testler `fake_async` ile: `test/data/` pipeline
      (queued→processing→ready sayım; →failed iade; validation; determinizm) +
      `test/presentation/studio_cubit_test.dart` (canlı fold + feedback). Home UI `isFailed`'i
      zaten render ediyor.

## Kabul (MASTER_PLAN K6)
- Uçtan uca: yaz → üret → birkaç sn → ready → oynat; arka plandan dönüşte durum korunur.

## Firebase'e geçiş (Plan 02/03 sonrası)
`startGeneration` → callable Function (transaction'la kredi); generator → Function job;
istemci `where uid==me orderBy createdAt desc` Firestore stream'i. `StudioCubit` aynen kalır.
