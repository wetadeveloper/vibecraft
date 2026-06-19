# vibecraft — Master Build Plan
**Aklındaki "vibe"ı dakikalar içinde şarkıya çevir · Flutter + Firebase (Auth · Firestore · Functions · FCM)**
*Bu dosya projenin anayasasıdır. Claude Code / Claude Design promptları buraya referans verir; çelişki olursa bu dosya kazanır.*

> ⏱️ **Bağlam:** İş görüşmesi demosu, ~2 gün. Hedef "komple ürün" değil; **çalışan, şık, modern bir dikey dilim**:
> Splash → 2 Onboarding → bottom-nav'lı **detaylı Ana Sayfa** + arkada gerçekten çalışan Firebase katmanı.
> **Login ekranı YOK** — anonim auth ile sessiz oturum açılır (aşağıda gerekçe).
>
> **Kapsam dışı (bilinçli):** Gerçek AI müzik üretim API entegrasyonu (maliyet + süre). Yerine deterministik
> **simüle üretim pipeline'ı** kullanılır; mimari gerçek API'ye sonradan tek fonksiyon değişikliğiyle bağlanır.

---

## 0. Karar Özeti

| Konu | Karar | Gerekçe |
|---|---|---|
| Framework / platform | **Flutter (iOS + Android)** | Tek kod tabanı, 2 günde çalışan demo; görüşmede her iki platformda gösterilebilir. |
| Native parçalar | Yok (saf Flutter) | Demo kapsamı; ses oynatma için cross-platform paket yeter. |
| Backend | **Firebase** (Auth · Firestore · Cloud Functions · FCM) | Hızlı kurulum, gerçek-zamanlı durum, sunucu mantığı tek yerde. |
| Kimlik | **Anonim Authentication** (login ekranı yok) | Görüşmede istenen ekranlar splash+onboarding+anasayfa. Anonim auth ile login ekranı olmadan da gerçek `uid`, profil ve kredi takibi kurulur; ileride "hesabını bağla" ile yükseltilebilir. |
| Push / bildirim | **FCM** | Firebase yerel; ekstra sağlayıcı yok. |
| Bildirim tetiği | `generations/{id}.status: processing → ready` (Firestore trigger) → FCM | Mantık sunucuda; istemci sadece dinler. |
| AI müzik üretimi | **Simüle pipeline** (Cloud Function mock job) | Gerçek API maliyetli/yavaş; mimari prod-ready, sadece "generator" implementasyonu mock. |
| State yönetimi | **Riverpod** | Modern, test edilebilir, boilerplate az; Flutter 2025 standardı. |
| Dil / lokalizasyon | TR + EN (UI: Flutter `gen_l10n` / ARB) | Görüşmede TR; içerik release gerektirmeden çevrilebilir mimari. |
| Ürün adı | **vibecraft** | "Vibe" (his/atmosfer) + "craft" (ustalıkla üretmek). Mozart'tan ayrışan, jenerik olmayan isim. |
| Bundle / package ID | `com.vibecraft.app` | Demo için yeterli; gerçek yayında domain bağı kontrol edilir. |
| Para modeli | Ücretsiz kredi (3 üretim) + **paywall ekranı** (abonelik öncelikli + tek seferlik kredi paketi). Tasarım kapsamda; satın alma backend'i mock/iskelet. | "Aha" anını ücretsiz yaşat; krediler bitince paywall ile yükseltme sun. Gerçek ödeme entegrasyonu kapsam dışı, ekran + akış kapsamda. |
| Marka yönü | **Dark-first, derin studio-siyahı zemin + tek güçlü "spark" aksan** (coral→rose gradient, cyan'lı vibe-spektrum dalgası) | Kullanıcı dark istedi. Referansla aynı olmamak için: mor/violet **yasak**, ayrışma sıcak coral "spark" + canlı dalga motifiyle sağlanır. Renkler: `lib/core/theme/app_colors.dart`. |

---

## 1. Uygulama Uçtan Uca Nasıl İşler

### 1.1 Çekirdek döngü
Kullanıcı aklındaki bir fikri **metinle anlatır** (veya bir mood/janr seçer) → sistem birkaç saniyede
**dinlenebilir bir parça** üretir → kullanıcı dinler, beğenir, kütüphanesine kaydeder ve paylaşır.
**Marka anı:** "tek cümle yazdım, 20 saniye sonra elimde gerçekten çalan bir şarkı var" hissi — kullanıcının
arkadaşına ekran kaydı atacağı an.

### 1.2 Durum makinesi
```
generation:  draft ──(kullanıcı "Üret"e basar)──► queued
             queued ──(function işi alır)──► processing
             processing ──(başarı)──► ready    (track_url, duration, cover yazılır → push)
                        └─(hata / kredi yok)──► failed (nazik hata mesajı, kredi iade)
profile:     created ──(her başarılı üretim)──► credits -= 1 ; total_creations += 1
```

### 1.3 Ekran haritası (demo kapsamı)
1. **Splash** — marka anı; logo + waveform animasyonu; auth/anonim oturum + ilk veri hazırlanırken. Durumlar: yükleniyor, ilk açılış (→ onboarding), tekrar açılış (→ ana sayfa).
2. **Onboarding 1 — "Fikrini yaz, gerisini bize bırak"** — metinden müziğe vaadi; canlı yazı→dalga animasyonu. Durum: aktif/sayfa göstergesi.
3. **Onboarding 2 — "Dakikalar içinde, senin sesin"** — hız + paylaşım vaadi; "Başla" CTA. Durum: son sayfa, izin/başlangıç.
4. **Ana Sayfa (Home) — DETAYLI** — bottom-nav ana sekmesi. İçerik:
   - Selamlama + kalan kredi rozeti
   - **Prompt kartı** (büyük): "Nasıl bir vibe istiyorsun?" metin alanı + mood/janr chip'leri + "Üret" CTA
   - **Üretimlerin** (yatay liste): kart durumları → processing (skeleton/ilerleme), ready (kapak+oynat), failed
   - **Keşfet / ilham şablonları** (hazır prompt örnekleri)
   - Mini oynatıcı (bir parça çalarken alta yapışır)
   - **Durumlar:** boş (hiç üretim yok), dolu, üretim sürüyor, hata, kredi bitti.

**Bottom navigation (4 sekme):** `Ana Sayfa` · `Oluştur` · `Kütüphane` · `Profil`
> Demo derinliği **Ana Sayfa**'da. Oluştur/Kütüphane/Profil çalışır ama daha sade (placeholder değil, basit gerçek içerik).

5. **Paywall — "Pro'ya Geç"** — krediler bitince (veya "kredi al" ile) açılan modal/ekran. İçerik: değer vaadi + plan kartları (Aylık / Yıllık-vurgulu) + alternatif tek seferlik kredi paketi + "Pro'ya Geç" CTA + "geri yükle"/şartlar. Durumlar: ana (kredi bitti tetikli), kredi paketi varyantı, onay/sonrası, dark varyant. Kullanıcı kapana kısılmaz — kapat her zaman erişilebilir.

**Ek yüzeyler:** Üretim bitti push'u; (opsiyonel) paylaşım kartı.

### 1.4 Kritik akışlar
**A) İlk kullanıcı:** Aç → splash (anonim oturum + profil + 3 kredi) → onboarding 1 → 2 → Ana Sayfa → prompt yaz → "Üret" → kart "processing" → birkaç sn → "ready" + push → oynat. **İlk değer anı hedefi: < 60 sn.**
**B) Tekrar eden kullanım:** Aç → splash → doğrudan Ana Sayfa (onboarding görüldü) → yeni üretim / kütüphane.
**C) Kredi bitti:** "Üret" pasif + nazik açıklama ("Kredilerin bitti") → **Paywall ("Pro'ya Geç")** açılır → plan/kredi paketi seç → (mock) yükseltme → krediler/sınırsız ile akışa dön. Kullanıcı kapatabilir.

### 1.5 Çekirdek motor / iş kuralları (deterministik)
Gerçek üretim mock; ama **kurallar sunucuda** ve deterministik:
```
startGeneration(prompt, mood):
  - prompt boş/çok kısa → reddet (validation)
  - profile.credits <= 0 → reddet ("no_credits")
  - aksi halde: credits -= 1 (transaction), generations/{id} = {status: queued, prompt, mood, uid, createdAt}
  - mock generator: queued → processing → (≈ deterministik süre) → ready
      track_url  = seçili mood'a göre önceden tanımlı royalty-free örnek havuzundan deterministik seçim
      cover      = mood + prompt hash → deterministik prosedürel renk/gradient (aynı girdi → aynı kapak)
      duration   = sabit/örnekten
  - hata olursa → failed + kredi iade (transaction)
```
Nihai karar (kredi düşme, durum geçişi) **sunucuda**; istemci sadece önizleme/iyimser UI.

### 1.6 İkincil sistemler
- **Kredi:** Yeni profil = 3 kredi. Başarılı üretim −1, başarısızlık iade.
- **Prosedürel kapak:** `hash(prompt + mood)` → deterministik 2 renkli gradient + waveform deseni (aynı girdi → aynı görsel). İstemcide CustomPainter ile çizilir; harici görsel yok.

---

## 2. Veri Modeli (Firestore)

> Firestore (SQL değil). Erişim kuralları `firestore.rules` içinde; yazma kritik yollar **Functions** üzerinden.

```
profiles/{uid}
  - displayName: string        (default "Misafir")
  - locale: string             (cihazdan)
  - credits: number            (default 3)
  - totalCreations: number     (default 0)
  - fcmToken: string|null
  - createdAt: timestamp

generations/{genId}
  - uid: string                (sahibi)
  - prompt: string
  - mood: string               (chip: "chill" | "energetic" | "lofi" | "epic" | "romantic" ...)
  - status: "queued"|"processing"|"ready"|"failed"
  - trackUrl: string|null
  - coverSeed: string          (prosedürel kapak için)
  - durationSec: number|null
  - error: string|null
  - createdAt / updatedAt: timestamp
```

```js
// firestore.rules (kritik politika — birebir)
match /profiles/{uid} {
  allow read:  if request.auth.uid == uid;
  allow create, update: if false;          // sadece Functions yazar (admin SDK)
}
match /generations/{id} {
  allow read:   if request.auth.uid == resource.data.uid;     // kullanıcı sadece kendi üretimlerini görür
  allow create, update, delete: if false;                     // tüm yazma Functions üzerinden
}
```

**Realtime:** İstemci `generations` koleksiyonuna `where uid == myUid orderBy createdAt desc` ile **canlı abone** olur;
`processing → ready` geçişi UI'da otomatik düşer (skeleton → oynatılabilir kart).

---

## 3. Bildirim Mimarisi (FCM)

```
generations/{id} update (status: processing → ready)
   └─► Firestore trigger fonksiyonu (onGenerationStatusChange)
         └─► profile.fcmToken oku → locale'e göre metin seç → FCM gönder
```
- **Mantık tek yerde:** Tüm push Functions'tan; istemci sadece token verir + tıklamayı yönlendirir.
- **İstemci:** İzin akışı **ilk üretimden hemen önce** istenir (gerekçeli: "şarkın hazır olunca haber verelim"). Token alınca `profiles/{uid}.fcmToken`'a yazılır (callable function ile); refresh dinlenir.
- **Metin (TR/EN sözlüğü function içinde):** `ready → "🎵 Şarkın hazır! Dinlemek için dokun."`
- **Disiplin:** Sadece olay-tabanlı (üretim bitti). Spam yok. **Üst sınır: kullanıcı başına günde 5 bildirim.**

---

## 4. Lokalizasyon
- **UI:** Flutter `gen_l10n` + ARB (`lib/l10n/app_tr.arb`, `app_en.arb`). Hardcoded kullanıcı metni **YASAK**.
- **Dinamik içerik:** mood etiketleri ve ilham şablonları sözlükten; fallback = EN.
- **Push:** function içinde TR/EN sözlük; alıcının `profiles.locale`'ine göre seçilir.
- **Lansman dilleri:** TR (birincil, görüşme), EN.

---

## 5. TASARIM PROMPTLARI (Claude Design)

> Sıra: T1 → çıktıyı incele → T2 (T1 çıktısını ekle). Çıktıları `docs/design/` altına koy; Flutter teması token'ları buradan okuyacak.
> **Login ekranı yok.** Marka: aydınlık-öncelikli, editöryel, tek güçlü "spark" aksan, mor **yasak**, dark varyant da var.

### ▶ PROMPT T1 — Marka + Design System
```
Sen kıdemli bir mobil marka ve ürün tasarımcısısın. "vibecraft" adında bir iOS + Android
(Flutter) uygulaması tasarlıyoruz.

ÜRÜN: Kullanıcı aklındaki bir fikri tek cümleyle yazar (veya bir mood seçer); yapay zeka
dakikalar içinde dinlenebilir, tam bir şarkı üretir. Nota bilgisi gerekmez. Kullanıcı
"yaratıcı, güçlü ve biraz da büyülenmiş" hissetmeli.
Slogan ruhu: "Aklındaki vibe'ı şarkıya çevir."

KİŞİLİK: yaratıcı · enerjik · premium-ama-erişilebilir. Referans: bir müzik prodüktörünün
stüdyosunun sıcaklığı × modern bir tasarım editöryelinin nefesi/ferahlığı.
Kaçınılacak klişeler: koyu-mor "AI/teknoloji" estetiği, neon gradyan bombardımanı, stok
müzik notası ikonları, jenerik kart-üstüne-kart düzen. Görsel ana motif: SES DALGASI /
"vibe spektrumu" — yazıdan doğan canlı bir dalga formu.

ÖNEMLİ MARKA KISITI: Mor/violet renk YASAK. Tema AYDINLIK-ÖNCELİKLİ olsun (sıcak kırık-beyaz
/ krem zemin), tek güçlü imza aksan rengi seç (öneri: elektrik mercan/turuncu TONU veya canlı
bir spark; sen netleştir) + koyu mürekkep metin. Ayrıca DARK varyant da üret (saf siyah değil,
derin kömür gri).

İSTENEN ÇIKTI — tek bir design-system.html dosyası (390px mobil önizleme çerçevesinde):
1. Renk sistemi: light + dark tema, CSS custom properties olarak SEMANTİK token'lar:
   --bg, --surface, --surface-2, --primary (spark aksan), --on-primary, --text, --text-muted,
   --border, --success, --danger, --wave (dalga görselleştirme rengi). Tüm metin/zemin
   ikilileri WCAG AA.
2. Tipografi: Google Fonts'tan TAM Türkçe karakter destekli 1 display + 1 text ailesi öner
   (örnek render ile kanıtla; ç,ğ,ı,İ,ş,ö,ü görünsün). Ölçek tablosu: display/h1/h2/body/
   caption — px ve line-height.
3. Spacing (4'lü grid), radius ve elevation token tablosu.
4. Bileşen örnekleri (canlı HTML): birincil/ikincil/pasif buton; büyük "prompt kartı" (metin
   alanı + mood chip satırı + Üret CTA); üretim kartı 3 durumda (processing skeleton, ready
   kapak+oynat, failed); kredi rozeti; bottom navigation bar (4 sekme, aktif/pasif); mini
   oynatıcı çubuğu.
5. SANAT YÖNÜ: "vibe spektrumu" dalga motifi için SVG ile 2-3 stil denemesi (statik kareler) +
   prosedürel kapak görseli için 4 örnek (mood'a göre değişen gradient + dalga deseni).
6. Logo: 3 SVG konsept, dalga/spektrum motifinden türetilmiş.

KISITLAR: Stok illüstrasyon yok, emoji-art yok; her şey vektör/CSS. Örnek metinler GERÇEK
Türkçe olacak (lorem ipsum yasak). Örnek promptlar: "yağmurlu bir gecede lo-fi", "zafer
kutlaması için epik orkestra", "sahilde gün batımı chill". Örnek isimler: "Yağmur Sonrası",
"Gece Sürüşü", "İlk Işık".
```

### ▶ PROMPT T2 — Çekirdek Ekranlar (hi-fi)
```
Ekteki design-system.html bu projenin tasarım anayasası — renkleri, tipografiyi, token'ları,
[SEÇTİĞİM SANAT YÖNÜ: __] ve [SEÇTİĞİM LOGO: __] aynen kullan.

vibecraft'ın çekirdek ekranlarını tek bir screens.html dosyasında, yan yana 390px telefon
çerçeveleri halinde, yüksek sadakatle tasarla. Her ekranın altına 1-2 cümle tasarım gerekçesi yaz.
LOGIN EKRANI YOK.

EKRANLAR ve DURUMLAR:
1. SPLASH — logo + "vibe spektrumu" dalga animasyonunun durağan bir karesi; alta ince yükleniyor.
2. ONBOARDING 1 — "Fikrini yaz, gerisini bize bırak." Üstte yazıdan doğan dalga görseli, altta
   açıklama + sayfa göstergesi (1/2) + İleri.
3. ONBOARDING 2 — "Dakikalar içinde, senin sesin." Hız + paylaşım vaadi, "Başla" birincil CTA.
4. ANA SAYFA — DOLU durum (EN DETAYLI ekran): selamlama + kalan kredi rozeti (2/3); büyük prompt
   kartı (placeholder "Nasıl bir vibe istiyorsun?"), altında mood chip'leri; "Üretimlerin"
   yatay listesi: 1 ready kart (kapak + başlık "Gece Sürüşü" + oynat) + 1 processing kart
   (skeleton/ilerleme); "İlham" şablon satırı; altta bottom nav (Ana Sayfa aktif) ve mini oynatıcı.
5. ANA SAYFA — BOŞ durum varyantı: hiç üretim yokken motive edici boş-durum + örnek prompt çağrısı.
6. ANA SAYFA — KREDİ BİTTİ varyantı: "Üret" pasif + nazik açıklama.

AYRICA: Ana Sayfa (dolu) ve Onboarding 2'nin DARK tema varyantını da ekle.
İçerikler gerçek Türkçe; örnek parça isimleri "Gece Sürüşü", "Yağmur Sonrası", "İlk Işık". Lorem yasak.
```

### ▶ PROMPT T3 — Paywall / "Pro'ya Geç"
```
Ekteki design-system.html bu projenin tasarım anayasası — renk token'larını, tipografiyi,
spacing/radius/elevation ölçeklerini, [SEÇTİĞİM SANAT YÖNÜ: __] dalga motifini ve
[SEÇTİĞİM LOGO: __] aynen kullan. Yeni hiçbir ham hex/px uydurma; her şey token'dan gelsin.

vibecraft için PAYWALL / "Pro'ya Geç" ekranını tek bir paywall.html dosyasında, yan yana
390px telefon çerçeveleri halinde, yüksek sadakatle tasarla. Her çerçevenin altına 1-2 cümle
tasarım gerekçesi yaz.

BAĞLAM: Kullanıcı 3 ücretsiz krediyle başlar. Krediler bitince "Üret" pasifleşir ve nazik bir
açıklamayla bu ekran açılır. Amaç: baskı yapmadan, "aha" anını yaşamış kullanıcıya değer
sunmak. His: yaratıcı · premium-ama-erişilebilir; agresif/karanlık "satış" tonu YOK.

ÖNEMLİ MARKA KISITI (T1 ile aynı): Mor/violet YASAK. Tek imza aksan = spark (mercan/turuncu).
Vurgulu planı ve CTA'yı spark + "vibe spektrumu" dalga motifiyle öne çıkar. Stok illüstrasyon,
emoji-art, neon gradyan bombardımanı yok; her şey vektör/CSS. Lorem ipsum YASAK — gerçek Türkçe.

PARA MODELİ (varsayılan — istersen sadeleştir):
- BİRİNCİL: Abonelik. İki plan kartı: "Aylık" ve "Yıllık". Yıllık = vurgulu kart
  ("En popüler" / "%~40 tasarruf" rozeti, spark çerçeve). Fiyatlar örnek/placeholder.
- İKİNCİL: Tek seferlik kredi paketi alternatifi (örn. "10 kredi" / "30 kredi") — ikincil,
  daha sönük bir bölüm ya da sekme olarak. (Bu bölümü kaldırırsan ekran sade abonelik olur.)

İSTENEN ÇERÇEVELER ve DURUMLAR:
1. PAYWALL — ANA (kredi bitti ile tetiklenmiş): kapatma (X) + dalga başlığı + değer vaadi;
   3-4 değer maddesi (Sınırsız üretim / Öncelikli hızlı kuyruk / Daha uzun ve yüksek kaliteli
   parçalar / Ticari kullanım hakkı); iki plan kartı (Aylık / Yıllık-vurgulu, seçili belli);
   birincil CTA "Pro'ya Geç"; altında küçük "İstediğin an iptal et" + "Satın alımları geri yükle"
   + şartlar/gizlilik linkleri.
2. PAYWALL — KREDİ PAKETİ varyantı: tek seferlik paket kartlarının seçili olduğu hal.
3. ONAY/SONRASI — zarif başarı durumu: spark dalga + "Pro aktif" / güncel kredi-sınırsız rozeti.
4. DARK tema varyantı: PAYWALL ANA ekranının koyu hali (derin kömür gri, saf siyah değil).

ERİŞİLEBİLİRLİK: Tüm metin/zemin ikilileri WCAG AA; CTA dokunma hedefi ≥ 44px; "kapat" her zaman
erişilebilir (kullanıcı kapana kısılmış hissetmesin).

Plan adları "Aylık" / "Yıllık", rozet "En popüler"; değer maddeleri yukarıdaki gerçek cümleler.
```

---

## 6. CLAUDE CODE PROMPTLARI (Flutter + Firebase)

> Hazırlık (K0): Flutter projesi oluştur, bu dosyayı `docs/PLAN.md`, tasarım çıktılarını `docs/design/` altına koy.
> Aşağıdaki CLAUDE.md'yi repo köküne koy. Her K promptundan sonra: `dart format` + `flutter analyze` + test + commit.
> **2 günlük öncelik sırası:** K1 → K3 → K4 → K6/K7 (Ana Sayfa) → K9 (push). K8 zaman kalırsa.

### ▶ CLAUDE.md (repo köküne)
```markdown
# vibecraft — Proje Bağlamı

## Ürün
Metinden/mood'dan AI şarkı üretici. Detaylı spec: docs/PLAN.md (anayasa — çelişkide PLAN.md
kazanır, ama önce sor). Demo kapsamı: splash + 2 onboarding + detaylı ana sayfa + çalışan
Firebase katmanı. Login ekranı YOK (anonim auth). Gerçek AI API yok (simüle üretim).

## Stack
- Flutter (iOS + Android). State: Riverpod. Router: go_router. Modeller: freezed + json.
- Backend: Firebase — Auth (anonim), Firestore, Cloud Functions (TypeScript), FCM.
- Ses: just_audio (cross-platform oynatma).
- l10n: gen_l10n + ARB (tr, en). Hardcoded kullanıcı metni YASAK.

## Mimari Kurallar
- Katmanlar: domain (saf Dart, framework importu yok) / data (repository impl + Firebase) /
  presentation (widget + Riverpod). UI Firebase'e doğrudan dokunmaz; repository üzerinden.
- Çekirdek iş kuralları (kredi, durum geçişi, prosedürel kapak seed) domain'de + %100 unit test.
- Renk/spacing/typography SADECE tema token'larından; ham hex/px YASAK.
  Token kaynağı: docs/design/design-system.html.
- Sunucu mantığı (kredi düşme, durum, push) Functions'ta; istemci iyimser UI + canlı dinleme.

## Konvansiyonlar
- Conventional commits. Her görev sonunda flutter analyze + test temiz.
- Bundle/package ID: com.vibecraft.app.
```

### ▶ PROMPT K1 — İskelet, Tema, l10n, Rotalar
```
docs/PLAN.md ve CLAUDE.md'yi oku. Görevler:
1. Flutter projesini "vibecraft" olarak kur: app adı, applicationId com.vibecraft.app, Riverpod +
   go_router + freezed + just_audio bağımlılıkları.
2. docs/design/design-system.html token'larından tema üret: ColorScheme (light+dark), TextTheme
   (seçilen fontlar), spacing/radius sabitleri. Token adlarını birebir koru; ham değer yasak.
3. gen_l10n kurulumu; app_tr.arb + app_en.arb iskeleti + ilk ~30 string.
4. Rota iskeleti (go_router): /splash, /onboarding, /home (shell route + bottom nav: home,
   create, library, profile). Placeholder ekranlar, navigasyon çalışır.
5. README: kurulum + çalıştırma.
Kabul: derleme + tema geçişi (light/dark) + flutter analyze temiz.
Dokunma: katman yapısı dışına çıkma.
```

### ▶ PROMPT K2 — Firebase Kurulum + Firestore Şema + Kurallar
```
docs/PLAN.md Bölüm 2 + 3. Görevler:
1. FlutterFire kurulumu (firebase_options.dart); Auth, Firestore, Functions, Messaging paketleri.
2. firestore.rules: PLAN.md'deki kritik politikaları birebir yaz (profiles + generations sadece
   sahibi okur; tüm yazma Functions üzerinden).
3. functions/ (TypeScript) iskeleti; emulator suite (auth, firestore, functions) konfigürasyonu.
4. İstemci domain entity'leri (Profile, Generation, enum'lar freezed ile) + repository arayüzleri
   (UI yok).
Kabul: emulator ayağa kalkar; kurallar dokümante; analyze temiz.
```

### ▶ PROMPT K3 — Anonim Auth + Profil + Push Token
```
Görevler:
1. Splash'ta anonim oturum: signInAnonymously; uid alınınca onUserCreate (Auth trigger function)
   profiles/{uid} oluşturur (displayName "Misafir", credits 3, locale cihazdan, createdAt).
2. İstemci: ilk açılış mı / onboarding görüldü mü (SharedPreferences) → router redirect:
   splash → (görülmedi) onboarding → home, (görüldü) → home.
3. FCM: izin akışı ilk üretimden hemen önce (gerekçeli); token alınınca callable function
   setFcmToken → profiles.fcmToken; refresh dinle.
4. Auth state + profile Riverpod provider'ları + repository impl + testler.
Kabul: gerçek cihaz/emülatörde anonim oturum; profiles dokümanı + 3 kredi oluşur; analyze temiz.
```

### ▶ PROMPT K4 — Onboarding Akışı
```
docs/PLAN.md 1.3 (ekran 1-3) + docs/design/screens.html. Görevler:
1. Splash ekranı: logo + dalga animasyonu (motion'a sadık), auth/profil hazırlanırken.
2. 2 sayfalık onboarding (PageView + sayfa göstergesi); "Başla" → home; "onboarding görüldü"
   flag'i yazılır.
3. Riverpod + widget testleri (sayfa geçişi, flag yazımı, redirect).
Kabul: ilk açılış → onboarding → home; ikinci açılış → doğrudan home.
```

### ▶ PROMPT K5 — Çekirdek Motor (saf Dart, UI yok)
```
docs/PLAN.md 1.5 + 1.6. SADECE domain katmanı, framework importu yasak. Görevler:
1. Kredi kuralları (düşme/iade) saf fonksiyonlar.
2. Prompt validation (boş/çok kısa reddi).
3. Prosedürel kapak: hash(prompt+mood) → deterministik 2 renk + waveform seed. Aynı girdi → aynı çıktı.
4. KAPSAMLI testler: uç durumlar, determinizm. Coverage hedefi %100.
Kabul: testler yeşil; saf (yan etki yok).
```

### ▶ PROMPT K6 — Üretim Akışı + Simüle Pipeline (Functions)
```
docs/PLAN.md 1.2 durum makinesi + 1.5. Görevler:
1. callable function startGeneration(prompt, mood): transaction'la kredi kontrol/düş; generations
   dokümanı status=queued oluştur; jobId döndür.
2. Simüle generator: queued → processing → (kısa deterministik gecikme) → ready; trackUrl mood'a
   göre önceden tanımlı royalty-free örnek havuzundan deterministik seçilir; coverSeed + duration
   yazılır. Hata → failed + kredi iade. (Gerçek AI API'ye geçiş: sadece bu fonksiyonun içi değişir.)
3. İstemci: prompt kartı + mood chip'leri → "Üret" → iyimser UI; generations canlı dinleme
   (where uid==me) → kartlar processing→ready otomatik güncellenir.
4. Bloc/Riverpod state PLAN.md 1.2'yi birebir modellesin; testler.
Kabul: uçtan uca tur (yaz → üret → birkaç sn → ready → oynat); arka plandan dönüşte durum korunur.
```

### ▶ PROMPT K7 — DETAYLI Ana Sayfa + Mini Oynatıcı (öncelik)
```
docs/PLAN.md 1.3 (ekran 4) + docs/design/screens.html. Bu en gösterişli ekran. Görevler:
1. Ana Sayfa: selamlama + kredi rozeti; büyük prompt kartı; mood chip'leri; "Üretimlerin" yatay
   liste (ready/processing/failed kart durumları); "İlham" şablonları; tüm durumlar (boş/dolu/
   üretiliyor/kredi bitti).
2. Prosedürel kapak görseli CustomPainter ile (K5 seed'inden); gereksiz repaint yok.
3. just_audio mini oynatıcı: bir parça çalarken alta yapışır; oynat/duraklat/seek.
4. Bottom navigation (4 sekme) shell route ile; Oluştur/Kütüphane/Profil sade ama gerçek içerik.
5. Golden/widget testler.
Kabul: benzersiz/doğru kapaklar; jank yok; tüm ana sayfa durumları gösterilir.
```

### ▶ PROMPT K8 — Kütüphane / Profil (zaman kalırsa)
```
Görevler:
1. Kütüphane: kullanıcının ready üretimleri (grid/list), oynatma, basit filtre (mood).
2. Profil: displayName düzenleme (callable update), kalan kredi, dil seçimi, bildirim anahtarı.
3. Repository + testler. Boş durumlar anlamlı.
Kabul: çok kayıtla akıcı; profil güncellemesi Functions üzerinden.
```

### ▶ PROMPT K9 — Push Hattı (Functions + FCM)
```
docs/PLAN.md Bölüm 3. Görevler:
1. Firestore trigger onGenerationStatusChange: status processing→ready olunca profiles.fcmToken
   oku → locale'e göre metin seç (TR/EN sözlük) → FCM gönder. Günlük 5 limit (sayaç).
2. İstemci: foreground bildirim gösterimi + tıklayınca ilgili üretime/oynatıcıya yönlendirme.
Kabul: üretim bitince push düşer; locale doğru; limit aşımı sessiz loglanır.
```

---

## 7. Görüşme Demo Kontrol Listesi
- [ ] Çalışan akış: aç → onboarding → ana sayfa → prompt yaz → üret → birkaç sn → ready → oynat → push.
- [ ] Light + dark tema geçişi sorunsuz.
- [ ] Boş / dolu / üretiliyor / kredi-bitti durumları ana sayfada gösterilebiliyor.
- [ ] Firebase emulator ile (veya gerçek proje) anonim auth + Firestore + Functions çalışıyor.
- [ ] `flutter analyze` temiz, domain testleri yeşil.
- [ ] Kısa "mimari anlatımı": neden anonim auth, neden simüle pipeline (gerçek API'ye geçiş tek fonksiyon), mantık neden sunucuda.
- [ ] (Artı puan) README + 60 sn'lik ekran kaydı.

---

*Sonraki adımlar (görüşme sonrası): gerçek AI müzik API entegrasyonu (startGeneration içini değiştir) · paywall + kredi paketleri · hesabını bağla (anonim → kalıcı hesap) · paylaşım kartı.*
