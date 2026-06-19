# {{PROJECT_NAME}} — Master Build Plan (ŞABLON)
**{{ONE_LINE_PITCH}} · {{TECH_STACK_SUMMARY: ör. Flutter + Supabase + FCM}}**
*Bu dosyayı repo'na `docs/PLAN.md` olarak koy. Claude Code promptları bu dosyaya referans verir; çelişki olursa bu dosya kazanır.*

---

## 📋 BU ŞABLON NASIL KULLANILIR

> Bu dosya, sıfırdan bir ürünü "fikir → tasarım → uçtan uca kodlanmış MVP" hattına sokan
> tekrar kullanılabilir bir master plan iskeletidir. Yeni proje açarken:
>
> 1. Dosyayı yeni repo'ya kopyala, adını **MASTER_PLAN.md** (veya `docs/PLAN.md`) yap.
> 2. Aşağıdaki **yer tutucuları** doldur ve sonra bu kullanım bölümünü sil:
>    - `{{...}}` → tek satırlık değer (proje adı, bundle id, slogan...).
>    - `‹...›` → blok halinde yazman gereken içerik (akış, kural, liste...).
>    - `> 💡 REHBER:` → seni yönlendiren not; doldurduktan sonra notu sil.
> 3. **Karar tablosunu (Bölüm 0) önce doldur** — diğer her şey ondan türer.
> 4. Tasarım promptlarını (T1→T3) sırayla çalıştır, çıktıları `docs/design/`e koy.
> 5. Kod promptlarını (K0→K10) sırayla çalıştır; her birinden sonra:
>    lint/format + test + commit, sonra bir sonrakine geç.
>
> **Tasarım felsefesi (taşınabilir ilkeler — projeden bağımsız geçerli):**
> - Tek bir "anayasa" dosyası (bu dosya) tüm kararların doğruluk kaynağıdır.
> - Backend mantığı tek yerde toplanır → ileride taşıma kolay olur.
> - Domain/iş mantığı saf, framework'süz ve %100 test edilir.
> - Tasarım token'ları tek kaynaktan; UI'da ham değer (hex/px) yasak.
> - Her faz "Kabul kriteri" ile biter; kriter sağlanmadan ilerleme yok.

---

## 0. Karar Özeti

> 💡 REHBER: Bu tablo projenin omurgasıdır. Her satırda **Karar** + **Gerekçe** yaz —
> gerekçesiz karar, sonra tartışma açar. Aşağıdaki satırlar evrensel iskelet;
> projene göre satır ekle/çıkar.

| Konu | Karar | Gerekçe |
|---|---|---|
| Framework / platform | **{{FRAMEWORK}}** | ‹neden bu? hangi kısıt zorladı (çapraz platform, ekip bilgisi, mevcut template)?› |
| Native parçalar | {{NATIVE_PARTS: ör. iOS widget, ödeme, kamera}} | ‹neden native gerekti, kapsamı ne kadar dar?› |
| Backend | **{{BACKEND}}** | ‹neden? veri modeli, ölçek, taşınabilirlik gerekçesi› |
| Push / bildirim altyapısı | {{PUSH_PROVIDER}} | ‹neden tek sağlayıcı, neyi KULLANMIYORUZ?› |
| Bildirim tetiği | ‹olay → tetik zinciri› | ‹mantığın nerede toplandığı› |
| State yönetimi | {{STATE_MGMT}} | ‹ekip alışkanlığı / template uyumu› |
| Dil / lokalizasyon | {{LOCALES}} (UI: {{I18N_TOOL}}, içerik: ‹nerede?›) | ‹içerik release gerektirmeden güncellenebilmeli mi?› |
| Ürün adı | **{{PRODUCT_NAME}}** | ‹anlamı + mağaza/marka çakışma taraması tarihi› |
| Bundle / package ID | `{{BUNDLE_ID}}` | ‹domain bağı, deep link gereği› |
| Mağaza adı | {{STORE_NAME_LOCALIZED}} | |
| Para modeli | {{MONETIZATION}} ({{PHASE}}) | ‹rakiplere karşı konumlanma› |

---

## 1. Uygulama Uçtan Uca Nasıl İşler

### 1.1 Çekirdek döngü
> 💡 REHBER: Ürünün "kalbini" 1 paragrafta anlat. Kullanıcı ne yapar, sistem ne döndürür,
> tekrar eden ana döngü nedir? Burada UI'dan değil, **deneyimden** bahset.

‹Çekirdek döngüyü yaz. Örn: kullanıcı X yapar → sistem Y karar verir → Z ödül/sonuç →
durum güncellenir. Hangi an "marka anı" (kullanıcının arkadaşına anlatacağı an)?›

### 1.2 Durum makinesi
> 💡 REHBER: Ürünün ana nesnesinin (sipariş / oyun raundu / görev / sohbet...) yaşam
> döngüsünü ASCII diyagramı olarak çiz. Bu, hem backend trigger'larının hem de
> istemci bloc/state makinesinin birebir kaynağı olacak.

```
{{ANA_NESNE}}:  durum1 ──(olay)──► durum2
                                   ├─ koşul A → durum3 (sonuç=...)
                                   └─ koşul B → durum4 (sonuç=...)
{{ÜST_NESNE}}:  açık ──(N adım tamamlandı)──► tamamlandı → ‹yan etki: skor/streak/...›
```

### 1.3 Ekran haritası
> 💡 REHBER: Her ekranı **numara + isim + tek satır işlev + kritik durumları** ile yaz.
> Durumları atlamak en sık yapılan hata — boş durum, yükleniyor, hata, kilitli, bekleniyor.

1. **{{Ekran}}** — ‹işlev + kritik durumlar›
2. **{{Ekran}}** — ‹...›
3. ‹... gerektiği kadar ekran ...›

**Ek yüzeyler (widget / bildirim / paylaşım kartı vb.):**
‹Varsa platform yüzeylerini ve her birinin durumlarını listele.›

### 1.4 Kritik akışlar
> 💡 REHBER: En az şu personaları/akışları ayrı ayrı yaz; her biri "indir → ... → değer anı"
> şeklinde adım adım olsun. İlk değer anı (aha moment) kaç saniyede yaşanıyor — yaz.

**A) İlk kullanıcı / kurucu:** ‹adım adım›
**B) Davet edilen / ikinci kullanıcı (varsa):** ‹adım adım — ilk değer anı hedefi›
**C) Günlük/tekrar eden kullanım:** ‹adım adım — hedef süre›
**D) Pasif/kayıp kullanıcı geri kazanım:** ‹soğuma + win-back disiplini›

### 1.5 Çekirdek motor / iş kuralları (deterministik)
> 💡 REHBER: Ürünün "zekâsını" yapan saf mantığı (eşleştirme, puanlama, fiyatlama,
> öneri, doğrulama...) sözde-kod olarak yaz. İstemcide önizleme + sunucuda nihai karar
> ilkesini koru — hile/manipülasyon imkânsız olsun. Mümkünse LLM/harici API'siz tut.

```
‹normalize / hazırlık adımları›
‹karar fonksiyonu(girdi) → çıktı kuralları›
‹uç durumlar›
```
Nihai karar **sunucuda** verilir — istemci manipülasyonu imkânsız.

### 1.6 İkincil sistemler (skor / ilerleme / görselleştirme)
> 💡 REHBER: Gamification, ilerleme, prosedürel üretim gibi yan sistemlerin kurallarını
> netleştir. Determinizm önemliyse "aynı girdi → aynı çıktı" garantisini vurgula.

‹Puan/seviye kuralları, ilerleme mantığı, varsa prosedürel/üretken görsel kuralları.›

---

## 2. Veri Modeli

> 💡 REHBER: {{K2}} promptu bu bölümü migration olarak uygular. Tabloları, ilişkileri,
> kısıtları ve **yetkilendirme/erişim kurallarını (RLS / policy)** birebir buraya yaz.
> Güvenlik kritik politikaları (kim neyi ne zaman okur/yazar) örnek SQL ile somutlaştır.

```sql
-- ============ TABLOLAR ============
‹create table ... — her tabloda PK, FK, kısıtlar, default'lar›

-- ============ FONKSİYONLAR / TRIGGERLAR ============
-- ‹normalize fonksiyonu (immutable)›
-- ‹ana iş mantığı trigger'ları — 1.5'teki motorun sunucu tarafı›
-- ‹durum geçiş trigger'ları — 1.2 durum makinesinin sunucu tarafı›
-- ‹RPC'ler: yazma işlemleri istemciden değil RPC üzerinden›
-- ‹istatistik/agregasyon view'ları›

-- ============ ERİŞİM KONTROLÜ (RLS / policy) ============
-- ‹En kritik politikayı birebir yaz — örn. "kullanıcı X'i ancak Y koşuluyla görür"›
-- ‹Değiştirilemezlik gereken yerlerde UPDATE/DELETE policy'sini KASTEN yazma›
```

**Realtime / canlı veri:** ‹İstemci hangi tablolara, hangi filtreyle abone olur; hangi anlar canlı düşer?›

---

## 3. Bildirim Mimarisi

> 💡 REHBER: Olaydan cihaza giden zinciri tek diyagramda göster. Bildirim metinlerinin
> locale seçimi nerede yapılır? Spam'i önleyecek **disiplin/limit** kurallarını yaz.

```
‹olay (DB insert/update) ─► webhook/fonksiyon ─► push sağlayıcı ─► cihaz›
‹zamanlanmış iş (cron) ─► hatırlatma/win-back fonksiyonu›
```

- ‹Backend mantığının tek yerde toplandığı; gizli anahtarların nerede durduğu.›
- ‹İstemci tarafı: token alma + yenileme + çıkışta temizleme.›
- ‹Bildirim metinleri alıcının diline göre nerede seçilir.›
- **Bildirim tipleri ve disiplin:** ‹tip listesi + her birinin tetiği› · **Üst sınır: kullanıcı başına günde {{MAX_PUSH}} bildirim.**

---

## 4. Çoklu Dil / Lokalizasyon Stratejisi

> 💡 REHBER: UI metinleri, dinamik içerik, push ve paylaşım kartları için ayrı ayrı
> stratejini yaz. Mimariyi baştan N dile hazır kur (yeni dil = yeni dosya, kod değişmez).

- **UI:** {{I18N_TOOL}}, `‹dosya yapısı›`. Hardcoded kullanıcı metni YASAK.
- **Dinamik içerik:** ‹nerede saklanır, fallback dili nedir?›
- **Push:** ‹fonksiyon içinde sözlük / kaynak.›
- **Paylaşım/üretilen görseller:** ‹şablon metinleri kaynaktan; sayı/tarih locale-format.›
- **Lansman dilleri:** {{LAUNCH_LOCALES}}.

---

## 5. TASARIM PROMPTLARI

> 💡 REHBER: Sıra: T1 → çıktıyı incele/revize et → T2 (T1 çıktısını ekleyerek) → T3.
> Her çıktı tek HTML dosyası; beğendiklerini `docs/design/` altına koy — Claude Code
> tema token'larını buradan okuyacak. Aşağıdaki promptlar iskelet; köşeli parantezleri
> projene göre doldur.

### ▶ PROMPT T1 — Marka + Design System

```
Sen kıdemli bir mobil marka ve ürün tasarımcısısın. "{{PRODUCT_NAME}}" adında bir
{{PLATFORMS}} uygulaması tasarlıyoruz.

ÜRÜN: ‹1-2 cümle ürün özeti — kullanıcı ne yapar, ne hisseder.›
Slogan ruhu: "‹...›"

KİŞİLİK: ‹2-3 sıfat + "şu × bu" referansı (ör. X'in enerjisi × Y'nin dinginliği).
Kaçınılacak klişeler: ‹...›. Görsel ana motif: ‹...›.›

İSTENEN ÇIKTI — tek bir design-system.html dosyası ({{VIEWPORT: ör. 390px}} mobil
önizleme çerçevesinde):
1. Renk sistemi: light + dark tema, CSS custom properties olarak SEMANTİK tokenlar
   (‹projeye özel token listesi: --bg, --surface, --primary, --on-primary, --text,
   --text-muted, ve ürüne özgü olanlar...›). Tüm metin/zemin ikilileri WCAG AA.
2. Tipografi: Google Fonts'tan {{REQUIRED_GLYPHS: ör. TAM Türkçe karakter}} destekli
   1 display + 1 text ailesi öner (örnek render ile kanıtla). Ölçek tablosu:
   display/h1/h2/body/caption — px ve line-height.
3. Spacing (4'lü grid), radius ve elevation token tablosu.
4. Bileşen örnekleri (canlı HTML): ‹projenin kritik bileşenleri — buton varyantları,
   kart, input, ürüne özel özel durumlu bileşenler, navigasyon›.
5. ‹Varsa ürüne özel sanat yönü: SVG ile stil denemeleri, durum/evre önizlemeleri.›
6. Logo: 3 SVG konsept, ana motiften türetilmiş.

KISITLAR: Stok illüstrasyon yok, emoji-art yok; her şey vektör/CSS. Örnek metinler
GERÇEK {{CONTENT_LANG}} olacak (lorem ipsum yasak): ‹gerçek örnek metin ver›.
```

### ▶ PROMPT T2 — Çekirdek Ekranlar (hi-fi)

```
Ekteki design-system.html bu projenin tasarım anayasası — renkleri, tipografiyi,
token'ları ve [SEÇTİĞİM ‹varsa sanat yönü›: __] + [SEÇTİĞİM LOGO: __] aynen kullan.

{{PRODUCT_NAME}}'in çekirdek ekranlarını tek bir screens.html dosyasında, yan yana
{{VIEWPORT}} telefon çerçeveleri halinde, yüksek sadakatle tasarla. Her ekranın altına
1-2 cümle tasarım gerekçesi yaz.

EKRANLAR ve DURUMLAR (Bölüm 1.3'ten):
1. ‹Ekran + spesifik durum + gerçek içerik›
2. ‹...›
‹... kritik ekranların tamamı, önemli durum varyantlarıyla ...›

AYRICA: ‹1-2 önemli ekranın› DARK tema varyantını da ekle.
İçerikler gerçek {{CONTENT_LANG}}; isimler "‹örnek isimler›". Lorem yasak.
```

### ▶ PROMPT T3 — Hareket / Asset'ler (animasyon + widget + paylaşım + ikon)

```
Ekteki design-system.html ve screens.html'e sadık kalarak şunları üret, tek
motion-and-assets.html dosyasında:

1. ‹ANA ANİMASYON/KOREOGRAFİ› (CSS animasyonla canlı prototip + ms ms timeline tablosu):
   ‹0ms ... → ...ms ... → marka anı. Klişe kutlamadan kaçın; başarısızlık durumunun da
   nazik, yargılamayan bir animasyonu olsun.›

2. ‹VARSA WIDGET›: ‹boyutlar› × ‹durumlar›. Platform köşe yarıçapı/padding kurallarına uy.

3. ‹VARSA PAYLAŞIM KARTI›: 1080×1920 (story) + 1080×1080 (post). İçerik: ‹...›.
   SPOILER YOK. Ekran görüntüsü sosyalde iyi dursun (kontrast + hiyerarşi).

4. APP ICON: 3 öneri, 1024px. iOS squircle + Android adaptive maskelerinde önizlemeli;
   küçük boyutta (60px) okunaklılık testi.
```

---

## 6. CLAUDE CODE PROMPTLARI

> 💡 REHBER: **Hazırlık (K0):** (1) Template/boilerplate'i `{{PROJECT_NAME}}` olarak klonla.
> (2) Bu dosyayı `docs/PLAN.md`, tasarım çıktılarını `docs/design/` altına koy.
> (3) Aşağıdaki CLAUDE.md'yi repo köküne koy ve `‹...›` alanlarını doldur.
> (4) Her K promptundan sonra: lint/format + test + commit. Sonraki prompta öyle geç.
>
> Aşağıdaki K1–K10 sıralaması "altyapı → veri → kimlik → çekirdek özellik → ikincil
> özellikler → bildirim → platform yüzeyleri → yayın" mantığını izler. Projende olmayan
> fazı sil, eksik olanı ekle; ama **sırayı koru** — her faz öncekine yaslanır.

### ▶ CLAUDE.md (repo köküne)

```markdown
# {{PROJECT_NAME}} — Proje Bağlamı

## Ürün
‹1-2 cümle. Detaylı spec: docs/PLAN.md (anayasa — çelişkide PLAN.md kazanır, ama önce sor).›

## Stack
- ‹Framework + mevcut template; KATMAN YAPISINI DEĞİŞTİRME, katmanları yaz.›
- State: {{STATE_MGMT}}. DI: ‹...›. Router: ‹...›. Modeller: ‹...›.
- Backend: {{BACKEND}} — ‹yetenekler›.
- Push: {{PUSH_PROVIDER}} — ‹neyi KULLANMA?›.
- l10n: {{I18N_TOOL}}. Hardcoded kullanıcı metni YASAK.

## Mimari Kurallar
- ‹Domain/iş mantığı saf ve framework'süz; ana motorlar burada ve %100 unit testli.›
- ‹Repository arayüzleri domain'de; implementasyonlar data katmanında. UI backend'e
  doğrudan dokunmaz.›
- ‹Tarih/zaman/para gibi hassas hesaplar tek servis üzerinden.›
- ‹Renk/spacing/typography sadece tema token'larından; ham değer yasak.
  Token kaynağı: docs/design/design-system.html.›

## Konvansiyonlar
- Conventional commits. Her görev sonunda lint/format ve test temiz.
- Üretilen dosyalar elle düzenlenmez.
- Bundle ID: {{BUNDLE_ID}}.
```

### ▶ PROMPT K1 — İskelet, Tema, l10n, Rotalar

```
docs/PLAN.md'yi ve CLAUDE.md'yi oku. Görevler:
1. Template'i "{{PROJECT_NAME}}" projesine uyarla: app adı, bundle id {{BUNDLE_ID}},
   ‹flavor/environment'lar›.
2. docs/design/design-system.html'deki token'lardan tema üret: renk şeması (light+dark),
   tipografi (seçilen fontlar), spacing/radius sabitleri. Token adlarını birebir koru.
3. {{I18N_TOOL}} kurulumu; ‹dil dosyaları› iskeleti + ilk ~30 UI string'i.
4. Rota iskeleti: ‹/route listesi› — placeholder ekranlar, navigasyon çalışır.
5. README'ye kurulum ve çalıştırma komutları.
Kabul: ‹derleme + tema geçişi + lint temiz›.
Dokunma: template'in katman yapısı, DI kurulumu.
```

### ▶ PROMPT K2 — Veri Şeması + Erişim Kontrolü + Seed

```
docs/PLAN.md Bölüm 2'yi uygula. Görevler:
1. ‹migrations› altında sıralı dosyalar: uzantılar, tablolar, normalize fonksiyonu,
   trigger'lar (motor + durum geçişleri), RPC'ler, view'lar, TÜM tablolar için
   erişim politikaları (kritik politika birebir).
2. Motorun sunucu tarafı için test senaryolarını (varsa pgTAP, yoksa yorum bloğu) yaz.
3. seed: ‹N örnek kayıt› (‹çeşitlilik kriterleri›).
4. İstemci tarafında domain entity + data modelleri + repository iskeleti (UI yok).
Kabul: ‹db reset hatasız; politikalar dokümante; lint temiz›.
```

### ▶ PROMPT K3 — Kimlik (Auth) + Profil + Push Token

```
Görevler:
1. ‹Auth sağlayıcıları› ile giriş akışları (‹platform zorunlulukları›).
2. İlk girişte profil kaydı (display_name, cihaz locale'i).
3. Push kurulumu: izin akışı ‹nerede, gerekçeli›; token alınca profile'a yaz; çıkışta
   sil; token refresh dinle.
4. Oturum kalıcılığı + auth state'e göre router redirect.
5. Auth state yönetimi + repository + domain arayüz + testler.
Kabul: ‹gerçek cihazda giriş; token DB'de görünür; lint temiz›.
```

### ▶ PROMPT K4 — ‹Onboarding / Eşleşme / İlk Kurulum Akışı› + Deep Link

```
docs/PLAN.md 1.3 ve 1.4 (akış A/B). Görevler:
1. ‹Ana kurulum/onboarding akışı + ilgili kayıtlar.›
2. ‹Deep link / davet linki yakalama (giriş öncesi/sonrası), platform yapılandırmaları;
   gereken sunucu dosyalarını docs/deploy/ altına üret.›
3. ‹Manuel / alternatif giriş yolu.›
4. ‹Bekleme/ara durum ekranı + Realtime ile canlı geçiş.›
5. Bloc + testler (doğrulama, hatalı durum reddi, link parse).
Kabul: ‹uçtan uca akış iki gerçek cihazla / gerçek koşulda›.
```

### ▶ PROMPT K5 — Çekirdek Motor (Saf Dart/iş katmanı, UI Yok)

```
docs/PLAN.md 1.5 ve 1.6. SADECE domain katmanı, framework importu yasak. Görevler:
1. ‹Motor1›: normalize + karar fonksiyonu (sunucudaki ile BİREBİR aynı davranış).
2. ‹Motor2›: puan/seviye/fiyat kuralları.
3. ‹Motor3 (varsa prosedürel/üretken)›: deterministik — aynı girdi → aynı çıktı.
4. ‹Tarih/zaman servisi›: ‹kritik hesaplar›.
5. KAPSAMLI testler: uç durumlar, sınır değerleri, determinizm. Coverage hedefi %100.
Kabul: testler yeşil; saf fonksiyonlar (yan etki yok).
```

### ▶ PROMPT K6 — Çekirdek Özellik Akışı UI (durum makinesi)

```
docs/PLAN.md 1.2 durum makinesi + 1.3 ilgili ekranlar + docs/design/screens.html.
Görevler:
1. ‹Ana akış: başlat → girdi → kilit/onay → sonuç gösterimi.›
2. ‹Bekleme/ara ekran(lar)ı.›
3. Realtime: ‹ilgili tabloya abone ol, canlı geçişler; erişim kuralı gereği
   görünürlük mantığını repository tek sorguda çözsün.›
4. ‹Ana animasyon› docs/design/motion-and-assets.html koreografisine göre.
5. ‹Karar/onay ekranı (varsa) + RPC + karşı taraf bekleme durumu.›
6. ‹Özet ekranı → ana ekrana dönüş.›
7. Bloc durum makinesi PLAN.md 1.2'yi birebir modellesin; bloc testleri.
Kabul: ‹tam tur sorunsuz; arka plandan dönüşte durum doğru kurtarılır›.
```

### ▶ PROMPT K7 — ‹Ana Ekran / Görselleştirme›

```
docs/PLAN.md 1.6 + docs/design (seçilen stil). Görevler:
1. ‹Ana görselleştirme (CustomPainter / view): K5'teki spec'i çizer; durum/evreye göre
   değişir; performanslı, gereksiz repaint yok.›
2. ‹İlgili animasyonlar — koreografiye sadık.›
3. ‹Ana ekran: görselleştirme + günlük durum CTA'sı (tüm durumlar) + ikincil göstergeler.›
4. ‹Golden/snapshot testler — determinizm garantisi.›
Kabul: ‹benzersiz/doğru çıktı; jank yok›.
```

### ▶ PROMPT K8 — ‹İkincil Özellikler (Arşiv / İstatistik / Geçmiş)›

```
Görevler:
1. ‹Liste/arşiv: sıralama + filtre + sayfalama (cursor pagination).›
2. ‹İstatistik: sunucu view'ından grafikler (mümkünse harici chart paketi yok).›
3. Boş durumlar: motive edici/anlamlı boş-durum tasarımı.
4. Repository + bloc + testler; hesaplar sunucudan gelir, istemci yeniden hesaplamaz.
Kabul: ‹çok kayıtla akıcı; sınır durumlar (tz/hafta) doğru›.
```

### ▶ PROMPT K9 — Push Hattı (Fonksiyonlar + Webhook + Zamanlanmış İşler)

```
docs/PLAN.md Bölüm 3. Görevler:
1. ‹notify fonksiyonu: webhook payload → olay tipi → alıcı → locale metin → push gönder.
   Gizli anahtar secret'tan; OAuth/token yenileme dahil. Tip sözlüğü: ‹...›.›
2. Webhook kurulum SQL'i / adımları docs/deploy/notifications.md'ye.
3. Zamanlanmış işler: ‹hatırlatma› + ‹win-back (kullanıcı başına en fazla 1; gönderim
   logu tablosu)›.
4. İstemci: foreground bildirim + tıklayınca doğru ekrana yönlendirme.
5. Push limiti: kullanıcı başına günde {{MAX_PUSH}} — fonksiyonda sayaçla uygula.
Kabul: ‹uçtan uca bildirimler; locale doğru; limit aşımı sessiz düşürülüp loglanır›.
```

### ▶ PROMPT K10 — ‹Platform Yüzeyleri› + Paylaşım + Yayın Hazırlığı

```
Görevler:
1. ‹Widget / native yüzey entegrasyonu (her platform), tüm durumlar; güncelleme tetikleri.›
2. ‹Paylaşım kartı: offscreen render → PNG (1080×1920 + 1080×1080) → paylaş. Spoiler yok.›
3. App icon + splash: seçili ikon; ‹icon araçları + adaptive icon›.
4. Ayarlar ekranı: dil, bildirim anahtarları, veri dışa aktarma, hesap silme
   (mağaza zorunluluğu — tam silme).
5. docs/store/ altına: ‹mağaza metinleri (diller), anahtar kelimeler, gizlilik etiketi
   notları, yaş derecelendirme taslağı›.
Kabul: ‹platform yüzeyleri tüm durumları gösterir; paylaşım kartı sosyalde test edilmiş;
release build mağaza(lar) için derlenir›.
```

---

## 7. Mağaza & Yayın Kontrol Listesi

> 💡 REHBER: Bunların çoğu **kod yazmadan önce** halledilmeli (ad/domain kapma riski gerçek).

- [ ] **Hemen:** Mağaza(lar)da "{{PRODUCT_NAME}}" adını rezerve et; taslak oluştur.
- [ ] **Hemen:** `{{DOMAIN}}` domainini al (deep link doğrulama dosyaları için şart).
  Yedek ad/domain/bundle belirle.
- [ ] Geliştirici hesabı: App ID/package + ‹capabilities: deep link, push...›.
- [ ] ‹Auth sağlayıcı zorunlulukları (ör. Sign in with Apple).›
- [ ] Gizlilik: ‹tracking var/yok → ATT?›; veri etiketi: ‹toplanan veri›. Hesap silme +
  veri dışa aktarma uygulamada mevcut (K10).
- [ ] Yaş derecelendirme: ‹içerik bandı›.
- [ ] Kapalı test (TestFlight / Internal Track): ‹kaç kişi, ne kadar süre, hangi metrik
  gerçek veriyle ayarlanacak›.
- [ ] Lansman paylaşım kartının ilk versiyonunu organik çevreden paylaş.

---

*Sonraki üretim adımları (istenince): ‹başlangıç içerik havuzu› · ‹paywall metinleri› ·
‹ASO anahtar kelime seti›.*
