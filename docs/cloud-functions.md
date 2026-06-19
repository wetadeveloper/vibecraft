# vibecraft — Cloud Functions Rehberi

> Projedeki tüm backend mantığının yaşadığı yer: [`functions/src/index.ts`](../functions/src/index.ts).
> Bölge: **europe-west1** · Runtime: **Node.js 22** · Firebase Functions **v2** (biri v1).

---

## Özet (Önce Bunu Oku)

Bu projede **mimari kural net**: tüm Firestore **yazma** işlemleri Cloud Functions üzerinden (admin SDK) yapılır. `firestore.rules` istemcinin (telefondaki uygulamanın) **her yazma denemesini reddeder**. Yani uygulama Firestore'u sadece **okur**; veriyi değiştirmek istediğinde bir fonksiyon çağırır. Bu sayede krediler, abonelikler, promosyon kodları gibi hassas alanlar kurcalanamaz — tek doğruluk kaynağı backend'dir.

Fonksiyonlar 3 tipte:

| Tip | Nasıl tetiklenir | Bu projedeki örnekler |
|-----|------------------|------------------------|
| **Callable** (`onCall`) | Uygulama doğrudan çağırır (`httpsCallable`) | startGeneration, setFcmToken, setLocale, setDisplayName, goPro, addCredits, redeemPromoCode, toggleFavorite, shareGeneration |
| **Trigger** (Firestore/Auth olayı) | Bir döküman değişince otomatik | onUserCreate, onGenerationCreated, onGenerationStatusChange |
| **Scheduled** (`onSchedule`) | Zamanlanmış (günlük cron) | dailyChallenge, expireSubscriptions |

**Tipik kullanıcı yolculuğu** ve hangi fonksiyonların devreye girdiği:

1. **Kayıt** → `onUserCreate` profili oluşturur (3 kredi hediye) → `setLocale` cihaz dilini yazar.
2. **Üretim** → `startGeneration` 1 kredi harcayıp iş kuyruğa atar → `onGenerationCreated` işi işler (queued→processing→ready) → `onGenerationStatusChange` hazır olunca **push bildirimi** gönderir.
3. **Kütüphane** → `toggleFavorite` (yıldız), `shareGeneration` (paylaşım linki).
4. **Para/Yükseltme** → `goPro`, `addCredits`, `redeemPromoCode`.
5. **Arka plan** → `dailyChallenge` (günün teması), `expireSubscriptions` (süresi dolan Pro'ları kapat).

---

## Veri Modeli (Hızlı Referans)

| Koleksiyon | İçerik | Kim yazar |
|-----------|--------|-----------|
| `profiles/{uid}` | Kullanıcı: credits, isPro, proExpiresAt, fcmToken, locale, displayName, pushQuota | Sadece functions |
| `generations/{id}` | Üretilen parça: prompt, mood, status, trackUrl, favorite, shareId | Sadece functions |
| `profiles/{uid}/redeemedCodes/{code}` | Kullanılan promosyon kodları (tekrar kullanımı engeller) | redeemPromoCode |
| `promoCodes/{code}` | Promosyon kodu tanımları | Konsoldan elle (client'a kapalı) |
| `shared/{shareId}` | **Herkese açık** paylaşılan parça | shareGeneration |
| `challenges/{YYYY-MM-DD}` | Günün teması | dailyChallenge |

---

## Fonksiyonlar (Detaylı)

### 1. `onUserCreate` — Profil Tohumlama
- **Tip:** Auth trigger (v1, `auth.user().onCreate`)
- **Ne yapar:** Yeni bir kullanıcı oluşunca `profiles/{uid}` dökümanını varsayılanlarla yaratır: `displayName: "Misafir"`, `locale: "tr"`, **`credits: 3`**, `isPro: false`, `fcmToken: null`.
- **Neden var:** Kullanıcı uygulamaya girer girmez kullanabileceği başlangıç kredisi ve profil iskeleti olsun diye.
- **Not:** Cihaz dilini bu trigger göremez; onu uygulama sonradan `setLocale` ile bildirir.

### 2. `startGeneration` — Üretim Başlat (kredi harca)
- **Tip:** Callable
- **Çağıran:** [`firestore_generation_repository.dart:62`](../lib/data/repositories/firestore_generation_repository.dart#L62) — anasayfadaki "üret" akışı.
- **Ne yapar:** Prompt (≥4 karakter) ve mood (`chill/energetic/lofi/epic/romantic`) doğrular. Bir **transaction** içinde: kredi var mı bakar, yoksa `resource-exhausted` (→ istemcide "kredi yok") fırlatır; varsa **1 kredi düşer** ve `generations/{id}` dökümanını `status: "queued"` ile oluşturur.
- **Döner:** `{ id, status: "queued" }`.

### 3. `onGenerationCreated` — Sahte İşlemci (geçici)
- **Tip:** Firestore trigger (`generations/{id}` oluşunca)
- **Ne yapar:** Gerçek ses üretim backend'i gelene kadar onun yerine geçer. İş akışını yürütür:
  `queued` → (0.8s) → `processing` → (2.5s) → `ready`. Hazır olunca rastgele başlık, süre ve **çalınabilir demo ses URL'si** (SoundHelix) atar, ardından profilin `totalCreations` sayacını +1 yapar.
- **Not:** Gerçek üretilmiş ses K16'da gelecek; şimdilik demo parçalar çalıyor.

### 4. `onGenerationStatusChange` — Push Bildirimi 🔔
- **Tip:** Firestore trigger (`generations/{id}` güncellenince)
- **Ne yapar:** Status **`processing → ready`** geçişini yakalar ve kullanıcıya FCM push gönderir (parça hazır bildirimi).
- **Disiplin kuralları:**
  - Sadece olay-tabanlı (processing→ready), başka durumda göndermez.
  - Metin **dile göre** (TR/EN): *"🎵 Şarkın hazır! Dinlemek için dokun."*
  - **Günde kullanıcı başına en fazla 5 push** (`DAILY_PUSH_LIMIT`). Sayaç `profiles/{uid}.pushQuota` içinde transaction ile tutulur; eşzamanlı işler limiti aşamaz. Fazlası sessizce loglanır, gönderilmez.
  - Token yoksa veya kota dolmuşsa hiç göndermez.
- **Payload:** `data.generationId` taşır → uygulama bildirime dokununca ilgili parçayı açar.
- **İstemci tarafı:** [`push_listener.dart`](../lib/presentation/common/push_listener.dart) (ön planda SnackBar, dokununca parçayı oynatır).

### 5. `setFcmToken` — Push Token Kaydet
- **Tip:** Callable
- **Çağıran:** [`firebase_push_service.dart:94`](../lib/data/services/firebase_push_service.dart#L94) — ilk üretimden önce izin alınınca ve her token yenilenmesinde.
- **Ne yapar:** İstemcinin FCM token'ını `profiles/{uid}.fcmToken` alanına yazar (merge). `onGenerationStatusChange` bu alanı okuyarak push gönderir.

### 6. `setLocale` — Dil Kaydet
- **Tip:** Callable
- **Çağıran:** [`firebase_auth_repository.dart:47`](../lib/data/repositories/firebase_auth_repository.dart#L47) — giriş sonrası.
- **Ne yapar:** Cihaz dilini (`tr`/`en`) profile yazar. Push metinleri ve genel yerelleştirme buna bakar.

### 7. `setDisplayName` — İsim Değiştir
- **Tip:** Callable
- **Çağıran:** [`firestore_profile_repository.dart:57`](../lib/data/repositories/firestore_profile_repository.dart#L57) — profil ekranı.
- **Ne yapar:** Kullanıcının görünen adını günceller (1–40 karakter). Değişiklik canlı `profiles/{uid}` snapshot'ı üzerinden ekrana yansır.

### 8. `goPro` — Pro'ya Geç (mock)
- **Tip:** Callable
- **Çağıran:** [`firestore_profile_repository.dart:69`](../lib/data/repositories/firestore_profile_repository.dart#L69) — paywall (T3).
- **Ne yapar:** `isPro: true` yapar (sınırsız kredi). **Gerçek ödeme/fatura doğrulaması yok** — şimdilik mock yükseltme.

### 9. `addCredits` — Kredi Paketi Ekle (mock)
- **Tip:** Callable
- **Çağıran:** [`firestore_profile_repository.dart:82`](../lib/data/repositories/firestore_profile_repository.dart#L82) — kredi paketi satın alma (T3).
- **Ne yapar:** 1–30 arası tek seferlik kredi ekler. Gerçek ödeme kapsam dışı (mock).

### 10. `redeemPromoCode` — Promosyon Kodu Kullan
- **Tip:** Callable
- **Çağıran:** [`firestore_profile_repository.dart:94`](../lib/data/repositories/firestore_profile_repository.dart#L94).
- **Ne yapar:** `promoCodes/{code}` dökümanını **atomik** olarak kullanır. Transaction içinde kontrol eder: kod var mı, süresi geçmiş mi, kullanım limiti dolmuş mu, bu kullanıcı daha önce kullanmış mı. Sonra ödülü verir:
  - `type: "credits"` → kredi ekler.
  - `type: "pro"` → Pro süresini uzatır (aktif aboneliğin üstüne ekler, erken kullanınca kalan günler kaybolmaz).
  
  Ardından kodun `uses` sayacını artırır ve `profiles/{uid}/redeemedCodes/{code}` altına kaydeder (aynı kod iki kez kullanılamaz).
- **Hatalar:** `not-found` (kod/profil yok), `failed-precondition` (süresi geçmiş / tükenmiş / zaten kullanılmış / yanlış yapılandırılmış), `invalid-argument` (format hatalı; `^[A-Z0-9]{3,32}$`).

### 11. `toggleFavorite` — Favori (yıldız) Aç/Kapat
- **Tip:** Callable
- **Çağıran:** [`firestore_generation_repository.dart:84`](../lib/data/repositories/firestore_generation_repository.dart#L84) — kütüphane (K14.1).
- **Ne yapar:** `generations/{id}.favorite` alanını tersine çevirir. Sadece **sahibi** yapabilir (`permission-denied` aksi halde). Kalp ikonu canlı snapshot'tan güncellenir.

### 12. `shareGeneration` — Parçayı Paylaş
- **Tip:** Callable
- **Çağıran:** [`firestore_generation_repository.dart:99`](../lib/data/repositories/firestore_generation_repository.dart#L99) — kütüphane (K14.2).
- **Ne yapar:** **Hazır** bir parçayı herkese açık `shared/{shareId}` dökümanı olarak yayımlar ve `https://vibecraft.app/s/{shareId}` linki döner. Sadece sahibi ve sadece `ready` durumdaki parça paylaşılabilir. **Idempotent:** ilk paylaşımda `shareId` parçaya damgalanır, tekrar paylaşınca aynı link döner.
- **⚠️ Güvenlik notu:** `shared/{id}` dünyaya açık, yani `trackUrl` herkese görünür olur. Demo URL'ler güvenli; gerçek üretilmiş ses (K16) buraya kopyalanmadan önce kısa-ömürlü/imzalı Storage URL'sine taşınmalı.
- **Hatalar:** `not-found`, `permission-denied` (sahip değil), `failed-precondition` (henüz hazır değil).

### 13. `expireSubscriptions` — Süresi Dolan Pro'ları Kapat
- **Tip:** Scheduled (her gün **03:00 Europe/Istanbul**)
- **Ne yapar:** `isPro == true && proExpiresAt < now` olan tüm profillerde `isPro: false` yapar. Toplu (batch, 450'lik) işler. **Kalıcı Pro** (`proExpiresAt == null`, mock `goPro`) hiç eşleşmez, asla süresi dolmaz. Idempotent.
- **Gereksinim:** Blaze planı (Cloud Scheduler) + `firestore.indexes.json`'daki bileşik index. (K12.2)

### 14. `dailyChallenge` — Günün Teması
- **Tip:** Scheduled (her gün **00:10 UTC**)
- **Ne yapar:** `challenges/{YYYY-MM-DD}` dökümanını günün temasıyla yazar (8'lik havuzdan UTC gün indeksine göre **deterministik** seçim). Anasayfa "günün teması"nı gösterip kullanıcıyı üretime teşvik eder. Aynı gün tekrar çalışırsa aynı dökümanı yazar (idempotent).
- **Neden UTC:** Döküman anahtarı istemcinin sorguladığı UTC günüyle aynı olsun, tarih kaymasın diye (Istanbul gece yarısı bir önceki UTC günüdür).
- **Gereksinim:** Blaze planı. (K15.1)

---

## Çapraz Kesen Notlar

- **Güvenlik modeli:** Tüm yazmalar burada; `firestore.rules` istemci yazmalarını reddeder. Krediler, Pro durumu, kotalar kurcalanamaz.
- **Auth zorunlu:** Tüm callable'lar `request.auth?.uid` kontrol eder, yoksa `unauthenticated` döner.
- **Transaction kullanımı:** Kredi harcama, push kotası, promosyon kodu, favori — yarış koşullarını önlemek için hep transaction içinde.
- **Mock olanlar:** `goPro`, `addCredits` (gerçek ödeme yok) ve `onGenerationCreated` (gerçek ses üretimi yerine demo). Bunlar gerçek entegrasyonla değişecek (K16, T3 billing).
- **Blaze gerektirenler:** Zamanlanmış işler (`dailyChallenge`, `expireSubscriptions`) Cloud Scheduler ister.
