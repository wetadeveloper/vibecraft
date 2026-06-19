# Plan 10 — Paywall ("Pro'ya Geç")

> MASTER_PLAN: §0 (para modeli), §1.3 (ekran 5), §1.4-C, §5 PROMPT T3.
> Gerçek ödeme **kapsam dışı**; ekran + akış kapsamda (mock yükseltme).
> Durum → [PROGRESS.md](PROGRESS.md#t3--paywall-proya-geç--03)

## Bağlam
3 ücretsiz kredi biter → "Üret" pasif + nazik açıklama → Paywall açılır. Amaç: baskı yapmadan,
"aha" anını yaşamış kullanıcıya değer sunmak. Ton: yaratıcı · premium-ama-erişilebilir.
Kullanıcı **kapana kısılmaz** — kapat (X) her zaman erişilebilir.

## Tasarım kaynağı → `docs/design/project/paywall.dc.html` (4 çerçeve)
1. **Ana (kredi bitti):** X kapat + dalga başlığı + değer vaadi.
2. **Kredi paketi varyantı:** tek seferlik paketlerin seçili hali.
3. **Onay — "Pro aktif":** başarı durumu (Sınırsız kredi rozeti).
4. **Dark tema varyantı.**

### Birebir içerik (tasarımdan — hardcode değil, l10n'e taşınacak)
- **Değer maddeleri:** Sınırsız üretim · Öncelikli hızlı kuyruk · Daha uzun, yüksek kaliteli
  parçalar · Ticari kullanım hakkı.
- **Planlar:** **Aylık** `₺149/ay` · **Yıllık** `₺89/ay` (`₺1.069/yıl`, **"EN POPÜLER"** + `%40 tasarruf`).
- **Kredi paketleri:** `10 kredi ₺99` (₺9,9/kredi) · `30 kredi ₺249` (₺8,3/kredi).
- **CTA:** "Pro'ya Geç" · altta "Satın alımları geri yükle" + şartlar/gizlilik.
- **Onay:** "Pro aktif." + Sınırsız kredi rozeti.
> Fiyatlar placeholder; l10n string'i olarak girilecek (TR birincil), gerçek ödeme kapsam dışı.

## Görevler
- [x] **Tasarım** — `docs/design/project/paywall.dc.html` eklendi (4 çerçeve, design-system
      token'larıyla, mor yasağı korunmuş).
- [x] **l10n** — paywall string'leri (değer maddeleri, plan/paket etiketleri, fiyatlar, CTA, onay)
      tr+en (`paywall*` anahtarları; placeholder'lı `paywallBuyPackCta`/`paywallCreditsBadge`).
- [x] **Paywall ekranı** — `presentation/paywall/paywall_screen.dart`: kapat (X, 44px) + akışkan
      `_FlowWave` başlığı + 4 değer maddesi + sekme (Abonelik/Kredi paketi) + iki plan kartı
      (Aylık / **Yıllık-vurgulu** "EN POPÜLER" + %40 tasarruf) + kredi paketi (10/30, "EN AVANTAJLI")
      + "Pro'ya Geç"/paket CTA + "geri yükle"/şartlar + onay durumu (Pro aktif · Kredilerin hazır)
      + dark (token-only `context.vibe`, mor yasağı korunmuş).
- [x] **Akış** — Home kredi-bitti `UpsellCard` "Kredi al" + kredi rozeti → `PaywallScreen`
      (fullscreen route). Mock yükseltme: `StudioCubit.goPro`/`addCredits` → `Profile.isPro`
      (sınırsız) / kredi bakiyesi; canlı profile stream'iyle akışa döner. Kapat her zaman erişilebilir.
      Firebase yolu için `goPro`/`addCredits` callable'ları + `profiles.isPro` seed eklendi.

## Kabul
- Kredi bitince Home'dan Paywall açılır; plan + kredi paketi seçimi + mock yükseltme + onay durumu;
  kapat her zaman çalışır; dark varyant token'lara saygılı.
- Mor/violet yasağı + token-only kuralı korunur.

## Bağımlılık
[Plan 07](07-home-shell.md) kredi-bitti durumu (upsell kartı + "Kredi al") bu ekrana bağlanır.
