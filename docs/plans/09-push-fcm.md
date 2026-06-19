# Plan 09 — Push Hattı (K9: Functions + FCM)

> MASTER_PLAN: K9 + §3. Önkoşul: [Plan 02](02-firebase.md), [Plan 03](03-auth-profile.md).
> Durum → [PROGRESS.md](PROGRESS.md#k9--push-hattı-fcm--02)

## Mimari (§3)
```
generations/{id} update (processing → ready)
  └─ Firestore trigger onGenerationStatusChange
       └─ profiles.fcmToken oku → locale'e göre metin (TR/EN sözlük) → FCM gönder
```

## Görevler
- [x] **Trigger Function** — `onGenerationStatusChange`: status processing→ready olunca
      `profiles.fcmToken` → locale metni (TR/EN) → FCM. **Günlük 5 bildirim limiti**:
      `profiles.pushQuota {day, count}` sayacı transaction içinde rezerve edilir; aşımda sessiz
      `logger.info` + gönderim yok. Metin: `🎵 Şarkın hazır! Dinlemek için dokun.` Payload'da
      `data.generationId` (istemci tıklamada parçayı açar).
- [x] **İstemci** — `PushService`'e `onForeground`/`onOpened`/`initialMessage` eklendi;
      `PushListener` (MaterialApp builder) foreground'da uygulama-içi SnackBar ("Dinle" aksiyonu),
      tıklamada (arka plan/kapalı) `StudioCubit.generationById` → `PlayerCubit.play`. Demo yolunda
      `NoopPushService` boş stream döner (no-op). İzin akışı [Plan 03](03-auth-profile.md)'te.

## Kabul (MASTER_PLAN K9)
- Üretim bitince push düşer; locale doğru; limit aşımı sessiz loglanır.

## Disiplin
Sadece olay-tabanlı (üretim bitti); spam yok; kullanıcı başına günde ≤5.
