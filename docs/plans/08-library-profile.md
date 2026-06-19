# Plan 08 — Kütüphane · Profil (K8)

> MASTER_PLAN: K8 ("zaman kalırsa", ama Shell sekmeleri gerçek içerik istiyor).
> Durum → [PROGRESS.md](PROGRESS.md#k8--kütüphane--profil--03)

## Görevler
- [ ] **Kütüphane** — kullanıcının `ready` üretimleri (grid/list); tıkla→oynat (`PlayerCubit`);
      basit mood filtresi (chip satırı). Boş durum: anlamlı mesaj + Ana Sayfa'ya yönlendirme.
      Kaynak: `StudioCubit.state.readyTracks`.
- [ ] **Profil** — displayName düzenleme (mock: yerel; Firebase'de callable update), kalan kredi +
      toplam üretim rozetleri, **dil seçimi** (`LanguageCubit`), **tema anahtarı** (`ThemeCubit`:
      açık/koyu/sistem), bildirim anahtarı (iskelet).
- [x] **Repository + testler** — `ProfileRepository.updateDisplayName` (mock: yerel mutasyon;
      Firestore: `setDisplayName` callable + functions); `StudioCubit.renameProfile`; Profil'de
      ad düzenleme diyaloğu (kendi `State`'inde controller). Testler: mock repo rename uç durumlar,
      `studio_cubit` rename fold, `library_screen_test` (çok kayıt + mood filtresi + boş durum),
      `profile_screen_test` (düzenle/kaydet + iptal).

## Kabul (MASTER_PLAN K8)
- Çok kayıtla akıcı; profil güncellemesi (Firebase'de) Functions üzerinden.

## Not
Tema/dil zaten `ThemeCubit`/`LanguageCubit` ile app-genel; Profil ekranı bunlara UI verir —
böylece MASTER_PLAN §7 "light/dark geçişi" demo'da Profil'den tetiklenebilir.
