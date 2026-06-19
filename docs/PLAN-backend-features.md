# PLAN — Backend Özellikleri (Functions + Push + Abonelik + Sosyal)

> **Mod:** PLANNING (kod yok). Bu dosya tek gerçek kaynaktır; her görev sonunda
> `[ ]` → `[x]` işaretle. Mevcut fazlama (`docs/plans/01-10`) bittikten **sonra**
> gelen K11–K17 fazlarıdır. Durum index'i: [PROGRESS.md](plans/PROGRESS.md).
> **Proje tipi:** MOBILE (Flutter) + BACKEND (Cloud Functions / TypeScript).
> Birincil ajanlar: `backend-specialist` (Functions/DB), `mobile-developer` (istemci).

---

## 1. Overview — Ne & Neden

vibecraft iskeleti hazır: anonim auth, kredi sistemi, mock üretim pipeline,
FCM push trigger (`onGenerationStatusChange`), mock `goPro`/`addCredits`. Bu plan
**mock'ları gerçeğe çevirir** ve yeni özellikler ekler:

1. **Bulut + Push prod** — emülatörden gerçek projeye (`vibecraft-2c9a2`) geçiş;
   iOS APNs (.p8 yüklendi) + Android FCM kurulumu; token'ın uçtan uca doğru iletimi.
2. **Abonelik sistemi** — süreli Pro (`proExpiresAt`), `expireSubscriptions` cron,
   `redeemPromoCode` (Firestore koleksiyonu). Gelir modeli: **abonelik + kredi paketi**.
3. **Sosyal** — `toggleFavorite` + `shareGeneration` (public `shared/{id}` + link).
4. **dailyChallenge** — `onSchedule` ile günün prompt teması (engagement).
5. **generateRealTrack** — önce ücretsiz-katmanlı API; beğenilmezse telifsiz havuz.
6. **Sağlamlık & güvenlik (önerilerim)** — `deleteAccount`, `cleanupStuckGenerations`,
   rate-limit, App Check.

### Kullanıcı kararları (Socratic Gate — kararlaştırıldı)
- **Store doğrulama (verifyPurchase):** App Store/Play abonelik kurulumu için zaman
  yok → **en sona, OPSİYONEL** (K17). O zamana kadar Pro/kredi **promo kod + mock**
  ile verilir.
- **Müzik API:** Önce **ücretsiz-katmanlı API** denenir (HF/Replicate free); olmazsa
  **telifsiz track havuzu**na düşülür.
- **Promo kodlar:** **Firestore koleksiyonu** (`promoCodes/{code}`), konsoldan yönetilir.
- **Gelir modeli:** **Aylık/yıllık abonelik + tek seferlik kredi paketleri**.

---

## 2. ⚠️ Kritik Kısıtlar (plana başlamadan oku)

| Kısıt | Etki |
|-------|------|
| **Blaze (pay-as-you-go) planı gerekir** | `onSchedule` (Cloud Scheduler) ve Functions'tan **dış API çağrısı** (Spark planı dış ağa çıkamaz) Blaze ister. Free tier kotasında kalınırsa fatura ~₺0. K11.5, K14, K15, K16 buna bağlı. |
| **Emülatörde FCM gerçekten push atmaz** | Gerçek cihaz push'u için `.firebaserc` gerçek projeye (`vibecraft-2c9a2`) çevrilmeli. Şu an default `demo-vibecraft`. |
| **iOS: APNs token ŞART** | `getToken()` çağrılmadan önce APNs token gelmeli, yoksa null/exception. Xcode capability + entitlement gerekir. (K11) |
| **Public `shared/{id}` = veri sızma riski** | `trackUrl` herkese açılır. Mock `asset://` güvenli; gerçek ses gelince Storage signed URL gerekir. (K14, K16) |
| **Gerçek ses → istemci oynatıcı borcu** | `PlayerCubit` şu an simüle (Timer). Gerçek `trackUrl` için `just_audio` entegrasyonu gerekir. (K16) |

---

## 3. Success Criteria — Ölçülebilir Çıktılar

- [ ] Gerçek iOS + Android cihazda üretim bitince **gerçek push** düşer; tıklayınca parça açılır.
- [ ] Promo kod girilince Pro/kredi tanımlanır; aynı kod ikinci kez kullanılamaz.
- [ ] `proExpiresAt` geçen kullanıcı ertesi gün cron ile otomatik `isPro=false` olur.
- [ ] Favori toggle Firestore'a yazar; paylaşılan link 3. kişide (giriş yapmadan) açılır.
- [ ] Home'da günün challenge'ı görünür; her gün otomatik değişir.
- [ ] `generateRealTrack` ya gerçek ses üretir ya da telifsiz havuzdan eşler (mock kalkar).
- [ ] `firebase functions` build temiz (`npm run lint` / `tsc --noEmit`), `flutter analyze` temiz, `flutter test` yeşil.

---

## 4. Tech Stack

| Katman | Teknoloji | Gerekçe |
|--------|-----------|---------|
| Functions | TypeScript, firebase-functions v2 (+ v1 auth trigger), firebase-admin | Mevcut `index.ts` ile aynı; tutarlılık |
| Zamanlama | `onSchedule` (v2 scheduler) | Cron; expireSubscriptions + dailyChallenge + cleanup |
| Push | FCM (admin `getMessaging`) + APNs (.p8) | Zaten kurulu; prod'a alınacak |
| DB | Firestore (admin SDK yazma; client read-only) | `firestore.rules` politikası birebir korunur |
| Depolama | Cloud Storage (gerçek ses gelince) | trackUrl + signed URL |
| İstemci | Flutter, flutter_bloc, get_it, go_router, firebase_messaging, cloud_functions | Mevcut mimari |
| Güvenlik | Firebase App Check (öneri) | Callable'ları kötüye kullanıma karşı korur |

---

## 5. File Structure (etkilenecek/eklenecek)

```
functions/src/
  index.ts                         # mevcut — yeni export'lar eklenecek (veya modüllere böl)
  subscriptions.ts (öneri)         # verifyPurchase, expireSubscriptions, redeemPromoCode
  social.ts (öneri)                # toggleFavorite, shareGeneration
  challenge.ts (öneri)             # dailyChallenge
  generation.ts (öneri)            # startGeneration + processor + generateRealTrack provider
firestore.rules                    # shared/{id} + challenges/{date} public read; promoCodes deny-all
firestore.indexes.json             # gerekirse expire/favorite sorgu index'leri
lib/domain/entities/profile.dart   # proExpiresAt + (ops.) plan alanı
lib/domain/entities/generation.dart# favorite alanı
lib/domain/repositories/...        # promo/favori/paylaşım/challenge arayüz metotları
lib/data/repositories/...          # firestore impl + mock impl
lib/data/services/...              # push prod sertleştirme (APNs garanti)
lib/presentation/...               # favori butonu, paylaş butonu, challenge kartı, promo alanı
android/app/google-services.json   # gerçek proje konfig (mevcutsa doğrula)
ios/Runner/...entitlements         # aps-environment + background modes
```

---

## 6. Task Breakdown (Faz faz)

> Her görev: **INPUT → OUTPUT → VERIFY** + Ajan + Skill + Bağımlılık + Rollback.

---

### K11 — Bulut'a Geçiş + Push Prod (APNs + Android FCM + Token)
**Ajan:** `backend-specialist` (config) + `mobile-developer` (istemci) · **Skill:** clean-code · **Bağımlılık:** yok (temel)

- [ ] **K11.1 — Gerçek projeye geçiş**
  INPUT: `.firebaserc` (`demo-vibecraft`), `firebase.json` (`vibecraft-2c9a2`).
  OUTPUT: `.firebaserc`'e gerçek proje alias'ı (`prod: vibecraft-2c9a2`); `firebase use`
  ile seçim; `google-services.json` ve `GoogleService-Info.plist` gerçek projeden indirilmiş.
  VERIFY: `firebase use` doğru projeyi gösterir; `flutter run` gerçek projeye bağlanır (log).
  ROLLBACK: emülatör alias'ına geri dön (`firebase use demo-vibecraft`).

- [ ] **K11.2 — iOS APNs kapasiteleri**
  INPUT: Firebase Console > Cloud Messaging'e yüklü `.p8` (yapıldı).
  OUTPUT: Xcode'da **Push Notifications** capability + **Background Modes → Remote notifications**;
  `Runner.entitlements`'ta `aps-environment` (development/production); istemcide `getToken()`
  öncesi **APNs token garantisi** (`getAPNSToken()` bekle / null guard).
  VERIFY: Gerçek iOS cihazda izin verilince `getToken()` non-null döner; `setFcmToken`
  callable çağrılır (Functions log'da `fcmToken set`).
  ROLLBACK: capability'leri kaldır; demo yolunda `NoopPushService` zaten no-op.

- [x] **K11.3 — Android FCM kurulumu**
  INPUT: `firebase.json` android `fileOutput: android/app/google-services.json`.
  OUTPUT: `google-services.json` mevcut; `POST_NOTIFICATIONS` izin akışı (Android 13+,
  `requestPermission` üzerinden); default bildirim kanalı + (ops.) bildirim ikonu meta-data.
  VERIFY: Gerçek/emülatör Android cihazda izin → token → `setFcmToken` log'u; test push görünür.
  ROLLBACK: kanal/meta-data geri al.
  ✅ `AndroidManifest`: `POST_NOTIFICATIONS` izni + FCM `default_notification_channel_id`/`_icon`
  meta-data; `strings.xml` kanal id/adı; `MainActivity.onCreate` O+ için `NotificationChannel`
  oluşturur. (Dart tarafı `FirebasePushService` zaten K9'da hazırdı.)
  ⏳ Kalan: K11.4 top-level `FirebaseMessaging.onBackgroundMessage` handler (cold-start/data mesaj).

- [ ] **K11.4 — Uçtan uca push doğrulama + background handler**
  INPUT: `onGenerationStatusChange` (mevcut), `PushListener` (mevcut).
  OUTPUT: `main()`'de top-level `FirebaseMessaging.onBackgroundMessage` handler kaydı
  (data mesajları için); foreground/tap/cold-start üç durum da test edilmiş.
  VERIFY: Üretim ready olunca gerçek cihaza push düşer; foreground SnackBar, tap → parça açılır,
  kapalıyken tap cold-launch → parça açılır. Günlük 5 limit korunur.
  ROLLBACK: handler kaydını kaldır (mevcut davranışa dönülür).

> **Not:** Push backend mantığı (`onGenerationStatusChange`) zaten K9'da yazıldı; K11 onu
> gerçek cihazda **çalışır** kılar. Yeni Functions kodu minimum, çoğu config + istemci.

---

### K12 — Abonelik Çekirdeği (süreli Pro + cron + promo)
**Ajan:** `backend-specialist` · **Skill:** clean-code, database-design · **Bağımlılık:** K11.1

- [x] **K12.1 — Profile şeması: süreli Pro**
  INPUT: `Profile` entity (`isPro: bool`), `onUserCreate` seed.
  OUTPUT: `proExpiresAt: Timestamp?` (+ ops. `plan: 'monthly'|'yearly'|null`) eklenir;
  `Profile.isPro` getter'ı `proExpiresAt > now` ile uyumlu; entity + mapper + seed güncel.
  VERIFY: `flutter analyze` temiz; profile mapper testi yeşil; süresi geçmiş Pro `hasCredits`
  davranışı doğru.
  ROLLBACK: alan opsiyonel; eski `isPro` bool davranışına düşülür.

- [x] **K12.2 — `expireSubscriptions` (onSchedule, günlük)**
  INPUT: `profiles` koleksiyonu, `proExpiresAt`.
  OUTPUT: Günlük çalışan v2 `onSchedule` Function: `isPro==true && proExpiresAt < now`
  olanları `isPro=false` yapar (batch). Idempotent.
  VERIFY: `proExpiresAt`'i geçmişe set edilmiş test profili cron sonrası `isPro=false`;
  emülatör/`functions:shell` ile manuel tetikleme log'u.
  ROLLBACK: scheduler'ı sil (Blaze gerekli — devre dışı bırakılabilir).

- [x] **K12.3 — `redeemPromoCode` (callable, Firestore-backed)**
  INPUT: `promoCodes/{code}` dokümanları (`type`, `credits`/`proDays`, `maxUses`, `uses`,
  `expiresAt`, `perUserOnce`).
  OUTPUT: Callable, **transaction** ile: kod var/aktif/limit/süre kontrol → `uses++` →
  profile'a kredi ekle veya `proExpiresAt` uzat → tek-kullanım kaydı (`profiles/{uid}`
  altında redeemedCodes veya subcollection) ile tekrar kullanım engeli.
  Hata kodları: `not-found`, `failed-precondition` (limit/süre/zaten kullanıldı).
  VERIFY: Geçerli kod → kredi/Pro tanımlanır; aynı kod 2. kez → `failed-precondition`;
  süresi geçmiş kod reddedilir. Emülatör testi.
  ROLLBACK: callable'ı kaldır; `promoCodes` deny-all kuralı zaten yazmayı engeller.

- [x] **K12.4 — Firestore kuralları + istemci**
  INPUT: `firestore.rules`, profil/promo arayüzleri.
  OUTPUT: `promoCodes/{code}` client read/write **deny** (sadece Functions); istemcide
  promo kod giriş alanı (Paywall/Profil) → `redeemPromoCode` callable; profil repo arayüzü.
  VERIFY: Client doğrudan promo okuyamaz/yazamaz; UI'dan kod girince bakiye/Pro canlı stream'le güncellenir.
  ROLLBACK: UI alanını gizle; kural deny zaten güvenli.

> **K12 durumu (2026-06-19):** Kod tamam — `functions` lint/build temiz, `flutter analyze`
> temiz, `flutter test` 68/68 yeşil (Profile süreli-Pro + mock promo redeem testleri eklendi).
> `firestore.indexes.json`'a `profiles (isPro, proExpiresAt)` composite index eklendi.
> **Kalan (sende):** Blaze + gerçek projede `firebase deploy --only functions,firestore:rules,firestore:indexes`;
> `promoCodes/{CODE}` dokümanı oluşturup emülatör/cihazda `redeemPromoCode` ve `expireSubscriptions`
> (functions:shell manuel tetik) uçtan uca doğrulaması. `expireSubscriptions` Cloud Scheduler (Blaze) ister.

---

### K13 — (yer tutucu) Abonelik UI bağlama
**Ajan:** `mobile-developer` · **Skill:** mobile-design · **Bağımlılık:** K12

- [ ] **K13.1 — Pro durum gösterimi**
  INPUT: `proExpiresAt`, Paywall ekranı (mevcut).
  OUTPUT: Profil/Paywall'da "Pro · bitiş tarihi" rozeti; süresi yaklaşınca yenileme uyarısı (ops.).
  VERIFY: Pro kullanıcıda bitiş tarihi doğru; non-Pro'da upsell korunur. `flutter test` yeşil.
  ROLLBACK: rozet gizle.

---

### K14 — Sosyal: Favori + Paylaşım
**Ajan:** `backend-specialist` + `mobile-developer` · **Skill:** clean-code, api-patterns · **Bağımlılık:** K11.1

- [x] **K14.1 — `toggleFavorite` (callable)**
  INPUT: `generations/{id}` (sahiplik: `uid`).
  OUTPUT: Callable, sahiplik kontrolü → `generations/{id}.favorite` toggle (server-side,
  rules client write'ı zaten engelliyor); `Generation` entity'ye `favorite: bool`.
  VERIFY: Sahip toggle → alan değişir; başkası `permission-denied`; istemci kalp ikonu canlı stream'le güncellenir.
  ROLLBACK: alan opsiyonel; callable kaldırılır.

- [x] **K14.2 — `shareGeneration` (callable + public doc)**
  INPUT: `generations/{id}`.
  OUTPUT: Callable, sahiplik kontrolü → `shared/{shareId}` public dokümanı oluşturur
  (`ownerUid`, `title`, `mood`, `coverSeed`, `trackUrl`, `createdAt`); paylaşım linki döner
  (`https://<host>/s/{shareId}` veya dynamic link). `unshare` (ops.) ile siler.
  VERIFY: Sahip paylaşır → `shared/{id}` oluşur, link döner; başkası paylaşamaz.
  ROLLBACK: `shared` koleksiyonunu temizle; callable kaldır.

- [x] **K14.3 — Public read kuralı + istemci derin link**
  INPUT: `firestore.rules`, `app_router.dart`.
  OUTPUT: `match /shared/{id} { allow read: if true; allow write: if false; }`; go_router
  `/s/:id` rotası → paylaşılan parça görüntüleme (giriş gerektirmez).
  VERIFY: Çıkış yapmış/3. cihaz linki açar, parçayı görür; yazma denemesi reddedilir.
  ROLLBACK: rotayı kaldır; kuralı deny'e çevir.
  ✅ `SharedTrack` entity + `SharedRepository` (firestore + mock) + `toSharedTrack` mapper;
  `SharedTrackScreen` (`/s/:id`, auth'suz, redirect muaf); DI iki backend'e de kayıtlı; l10n
  (TR/EN) eklendi. `flutter analyze` temiz, `flutter test` yeşil.
  ⚠️ **Risk:** `trackUrl` public olur — mock `asset://` güvenli; gerçek seste (K16) Storage
  signed URL / kısa ömürlü token gerekir.

> **K14 durumu (2026-06-19):** K14.1 + K14.2 kod tamam — `functions` lint/build temiz,
> `flutter analyze` temiz, `flutter test` 72/72 yeşil (favori toggle + paylaşım mock testleri eklendi).
> `Generation.favorite` alanı + mapper; `toggleFavorite`/`shareGeneration` callable + firestore/mock repo
> + `StudioCubit` metotları; `firestore.rules`'a `shared/{id}` (read:true/write:false). UI: ready kart
> üstünde kalp (favori toggle) + paylaş (link panoya kopyalanır). **K14.3 (deep-link viewer) ertelendi**
> — go_router `/s/:id` public ekran + auth'suz okuma + gerçek deep-link domain config sonraki tur.
> **Kalan (sende):** `firebase deploy --only functions,firestore:rules`; emülatör/cihazda favori toggle
> ve `shared/{id}` oluşumu E2E doğrulaması.

---

### K15 — dailyChallenge (onSchedule)
**Ajan:** `backend-specialist` + `mobile-developer` · **Skill:** clean-code · **Bağımlılık:** K11.1 (Blaze)

- [x] **K15.1 — `dailyChallenge` Function**
  INPUT: Küratörlü tema havuzu (kod içi sabit liste veya `challengePool` koleksiyonu).
  OUTPUT: Günlük `onSchedule` → `challenges/{YYYY-MM-DD}` yazar (`prompt`, `mood`, `theme`,
  `tr`/`en` metin). Deterministik/rotasyonlu seçim.
  VERIFY: Tetikleme sonrası bugünün dokümanı oluşur; ertesi gün farklı. Emülatör manuel tetik.
  ROLLBACK: scheduler sil; istemci challenge kartını gizler.
  ✅ `CHALLENGE_POOL` (8 tema, 5 mood) + UTC-gün indeksiyle deterministik rotasyon; doc id
  `utcDay()`. ⚠️ Zamanlama **UTC** (`Etc/UTC` 00:10) — Istanbul gece yarısı önceki UTC güne
  denk geldiği için off-by-one olmasın diye. `npm run lint`/`build` temiz.

- [x] **K15.2 — Public read + Home kartı**
  INPUT: `firestore.rules`, `home_screen.dart`.
  OUTPUT: `challenges/{date}` client read (auth'lu kullanıcı) allow; Home'da "Günün teması"
  kartı → dokun → prompt composer'a önyükler.
  VERIFY: Home bugünün challenge'ını gösterir; dokununca prompt dolar; `flutter test` yeşil.
  ROLLBACK: kartı gizle.
  ✅ `Challenge` entity (locale-çözümlü title/prompt) + `ChallengeRepository` (firestore +
  mock) + `toChallenge` mapper; `firestore.rules`'a `challenges/{date}` (read: auth!=null,
  write:false); `DailyChallengeCard` (FutureBuilder, boşsa gizlenir, dokun→`_fillPrompt`); DI
  iki backend'e de kayıtlı; l10n (TR/EN). `flutter analyze` temiz, `flutter test` 77/77 yeşil.

---

### K16 — generateRealTrack (ücretsiz API → telifsiz havuz fallback)
**Ajan:** `backend-specialist` (provider) + `mobile-developer` (oynatıcı) · **Skill:** clean-code, api-patterns · **Bağımlılık:** K11.1 (Blaze ŞART — dış API)

- [ ] **K16.1 — Üretim sağlayıcı soyutlama**
  INPUT: `onGenerationCreated` (faux processor).
  OUTPUT: `TrackProvider` arayüzü (`generate(prompt, mood) → {trackUrl, durationSec, title}`);
  mevcut faux mantık `MockProvider` olarak; processor provider'ı çağırır. Tek dosya swap'a hazır.
  VERIFY: Mock provider ile mevcut akış aynen çalışır (regresyon yok); emülatör smoke yeşil.
  ROLLBACK: provider arayüzü no-op; faux mantığa dön.

- [ ] **K16.2 — Ücretsiz-katmanlı API provider (deneme)**
  INPUT: HF Inference (MusicGen) veya Replicate free-tier API anahtarı (Functions config/secret).
  OUTPUT: `ApiTrackProvider`: API çağrısı → dönen ses **Cloud Storage**'a yaz → `trackUrl`
  download/signed URL; timeout + hata yakalama → fallback'e düşer.
  VERIFY: Test promptu gerçek ses üretir; Storage'a yazılır; trackUrl oynatılabilir.
  ⚠️ Rate-limit/cold-start/karasızlık gözlenir; **kabul edilebilir değilse K16.3'e geç.**
  ROLLBACK: provider'ı `MockProvider`'a çevir (config flag).

- [ ] **K16.3 — Telifsiz track havuzu (fallback)**
  INPUT: mood başına önceden yüklenmiş telifsiz mp3'ler (Storage).
  OUTPUT: `PoolTrackProvider`: mood + seed → havuzdan deterministik mp3 eşler; `trackUrl` =
  Storage URL. (API'siz, ücretsiz, üretken değil ama "gerçek ses".)
  VERIFY: Her mood için ses döner; tekrar üretimde tutarlı/çeşitli; oynatılır.
  ROLLBACK: Mock provider'a dön.

- [ ] **K16.4 — İstemci gerçek oynatma (`just_audio`)**
  INPUT: `PlayerCubit` (simüle Timer).
  OUTPUT: `just_audio` ile gerçek `trackUrl` çalma (asset:// + https); mini player + library oynatma.
  VERIFY: Gerçek parça çalar/durur/seek; mock asset yolu da çalışır; `flutter test` yeşil.
  ROLLBACK: simüle player'a dön (flag).
  > **Borç:** `PROGRESS.md` notlarındaki "just_audio entegrasyonu" borcu burada kapanır.

---

### K17 — verifyPurchase (STORE doğrulama) — OPSİYONEL / EN SON
**Ajan:** `backend-specialist` · **Skill:** clean-code, api-patterns · **Bağımlılık:** K12

> Kullanıcı kararı: App Store/Play abonelik kurulumu için zaman yok → **opsiyonel**.
> O zamana dek Pro/kredi K12 (promo + mock) ile veriliyor. Yapılırsa:

- [ ] **K17.1 — `verifyPurchase` (callable)**
  INPUT: istemciden satın alma token/receipt (Play `purchaseToken` / App Store JWS).
  OUTPUT: Google Play Developer API (androidpublisher) + App Store Server API ile **sunucu
  tarafı** doğrulama → `isPro`+`proExpiresAt` veya kredi yaz. Service account + key yönetimi.
  VERIFY: Geçerli receipt → entitlement; sahte receipt → reddedilir.
  ROLLBACK: callable kaldır; `goPro`/promo akışına dön.

- [ ] **K17.2 — Yenileme/iptal webhook'ları**
  INPUT: Play RTDN (Pub/Sub) + App Store Server Notifications V2.
  OUTPUT: `onRequest`/Pub/Sub trigger → yenileme/iptal/refund → `proExpiresAt` güncelle.
  VERIFY: Test bildirimleri profili doğru günceller.
  ROLLBACK: webhook endpoint'i kapat; `expireSubscriptions` cron güvenlik ağı olarak kalır.

> **Alternatif (daha hızlı):** RevenueCat (ücretsiz katman) → tek webhook function; receipt
> doğrulama yükü RevenueCat'te. K17'yi yapmaya karar verilirse bu yol önerilir.

---

### K18 — Sağlamlık & Güvenlik (önerilerim — şiddetle tavsiye)
**Ajan:** `backend-specialist` + `security-auditor` · **Skill:** clean-code, vulnerability-scanner

- [ ] **K18.1 — `deleteAccount` (callable) — store yayını için GEREKLİ**
  Auth kullanıcısı + tüm `profiles`/`generations`/`shared` + Storage dosyalarını siler (KVKK/GDPR).
  VERIFY: Çağrı sonrası kullanıcı verisi kalmaz; auth kaydı silinir.

- [ ] **K18.2 — `cleanupStuckGenerations` (onSchedule)**
  `processing`'de >N dk takılan üretimleri `failed` yapar + **krediyi iade eder**.
  VERIFY: Yapay takılı doküman cron sonrası failed + kredi geri yüklenmiş.

- [ ] **K18.3 — `startGeneration` rate-limit**
  uid başına saatlik/günlük üretim limiti (abuse + maliyet koruması; özellikle K16 dış API'de).
  VERIFY: Limit aşımında `resource-exhausted`; altında normal.

- [ ] **K18.4 — Firebase App Check**
  Callable'ları (özellikle `verifyPurchase`, `redeemPromoCode`, `startGeneration`) sahte
  istemcilere karşı korur (`enforceAppCheck`).
  VERIFY: App Check token'sız çağrı reddedilir; gerçek uygulamadan geçer.

---

## 7. Dependency Graph (özet)

```
K11.1 (bulut) ──┬─ K11.2/3/4 (push prod)
                ├─ K12 (abonelik) ── K13 (UI) ── K17 (store, ops.)
                ├─ K14 (sosyal)
                ├─ K15 (challenge) [Blaze]
                └─ K16 (gerçek ses) [Blaze] ── K16.4 (just_audio)
K18 (sağlamlık/güvenlik) ── K11.1 sonrası her an paralel
```

**Önerilen sıra:** K11 → K12 → K14 → K15 → K18.1/.2 → K16 → (K13, K18.3/.4) → K17 (ops.).

---

## 8. Riskler & Karşılık

| Risk | Karşılık |
|------|----------|
| Blaze açılmadan onSchedule/dış API deploy hatası | Önce Blaze'e geç (free kotada ~₺0); K11.5 ön-koşul. |
| iOS push gelmiyor | APNs token garantisi (K11.2) + capability/entitlement + gerçek cihaz (simülatör push almaz). |
| Public `shared` ile ses sızması | K16'da Storage signed URL; mock'ta `asset://` güvenli. |
| Ücretsiz müzik API güvenilmez | K16.2 timeout → K16.3 telifsiz havuza otomatik fallback. |
| Promo kod kötüye kullanımı | transaction + maxUses + perUserOnce + App Check (K18.4). |
| Mock → gerçek geçişte regresyon | Provider soyutlama (K16.1) + emülatör smoke + `flutter test` her fazda. |

---

## 9. Phase X — Final Doğrulama (her faz + kapanışta)

```bash
# Functions
cd functions && npm run lint          # tsc --noEmit, temiz olmalı
npm run build                          # tsc, hatasız

# Emülatör smoke (auth/firestore/functions)
firebase emulators:start --only functions,firestore,auth

# İstemci
flutter analyze                        # No issues found
flutter test                           # yeşil
```

- [ ] Functions build/lint temiz
- [ ] Emülatörde yeni callable/trigger/cron uçtan uca çalışır
- [ ] Gerçek cihazda push doğrulandı (K11)
- [ ] `flutter analyze` temiz · `flutter test` yeşil
- [ ] `firestore.rules` yeni public koleksiyonlar için doğru (shared read-only, promoCodes deny)
- [ ] PROGRESS.md güncellendi (yeni fazlar + durum)
- [ ] Mor/violet yasağı + token-only kuralı korundu (UI dokunuşlarında)

```markdown
## ✅ PHASE X COMPLETE
- Functions lint/build: ⬜
- Emülatör E2E: ⬜
- Gerçek cihaz push: ⬜
- flutter analyze/test: ⬜
- Tarih: ____
```
