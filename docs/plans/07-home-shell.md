# Plan 07 — Detaylı Ana Sayfa + Mini Oynatıcı + Shell (K7) ⭐

> MASTER_PLAN: K7 + §1.3 (ekran 4) + `screens.dc.html`. **En gösterişli ekran — demo merkezi.**
> Durum → [PROGRESS.md](PROGRESS.md#k7--detaylı-ana-sayfa--mini-oynatıcı--36)

## Görevler
- [x] **Shell + bottom-nav** — `presentation/shell/main_shell.dart`: 4 sekme
      (Ana Sayfa·Oluştur·Kütüphane·Profil) `IndexedStack` ile; aktif=primary.
- [x] **Mini oynatıcı** — `presentation/player/`: `PlayerCubit` (simüle oynatma, Timer) +
      `MiniPlayer` (nav üstünde yapışık, kapak+başlık+ilerleme+oynat/duraklat). Sekmeler arası kalıcı.
- [x] **Marka widget'ları** — `VibeLogoMark`, `VibeWordmark`, `ProceduralCover` (CustomPainter,
      seed'den gradient+dalga; `RepaintBoundary`/`shouldRepaint` ile gereksiz repaint yok).
- [ ] **Ana Sayfa ekranı** — `presentation/home/home_screen.dart`:
  - Selamlama (saat bazlı) + **kredi rozeti** (2/3; kredi=0'da danger ton).
  - **Prompt kartı**: çok satırlı metin alanı ("Nasıl bir vibe istiyorsun?") + caret motifi +
    **mood chip satırı** (chill/energetic/lo-fi/epik/romantik, seçili=primary) + **Üret CTA** (+"1 kredi").
  - **"Üretimlerin"** yatay liste: ready (kapak+başlık+oynat), processing (skeleton+ilerleme), failed.
  - **"İlham"** şablon satırı (hazır promptlar → tıkla→prompt'a yaz).
  - **Durumlar:** boş (wave+CTA), dolu, üretiliyor, kredi-bitti (Üret pasif + nazik mesaj +
    upsell kartı + "Kredi al" → [Paywall](10-paywall.md)).
- [ ] **Home alt-widget'ları** — `home/widgets/`: credit_badge, prompt_card, mood_chips,
      generation_card (3 durum), inspiration_tile, section_header. `StudioCubit` + `BlocListener`
      (feedback snackbar: started/invalidPrompt/noCredits).
- [ ] **Create / Library / Profile** — sade ama gerçek içerik (placeholder değil).

## Kabul (MASTER_PLAN K7)
- Benzersiz/doğru kapaklar; jank yok; tüm ana sayfa durumları gösterilir.

## Mimari
UI yalnız `StudioCubit`/`PlayerCubit` okur; veri `domain/repositories` arayüzlerinden gelir.
Renk/spacing/typo yalnız `context.vibe` + `context.textTheme` token'larından (ham hex yasak).
