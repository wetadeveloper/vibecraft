/**
 * vibecraft — Cloud Functions (Plan 02 skeleton, emulator-first).
 *
 * Scope of this phase: ALL Firestore writes happen here (admin SDK); the client
 * only reads. `firestore.rules` denies every client write, so these functions
 * are the single source of truth for `profiles/*` and `generations/*`.
 *
 *   - onUserCreate          (K3 owns the full version) — seed profile, 3 credits
 *   - startGeneration       callable — validate, spend a credit, enqueue a job
 *   - onGenerationCreated   faux processor — queued → processing → ready
 *   - onGenerationStatusChange  (K9 owns) — FCM push on ready, currently a stub
 *   - setFcmToken           callable — persist the client's FCM token
 *   - setLocale             callable — seed profiles/{uid}.locale from device
 */
import { initializeApp } from "firebase-admin/app";
import { getFirestore, FieldValue, Timestamp } from "firebase-admin/firestore";
import { getMessaging } from "firebase-admin/messaging";
import { setGlobalOptions } from "firebase-functions/v2";
import { onCall, HttpsError } from "firebase-functions/v2/https";
import { onSchedule } from "firebase-functions/v2/scheduler";
import {
  onDocumentCreated,
  onDocumentUpdated,
} from "firebase-functions/v2/firestore";
import * as functionsV1 from "firebase-functions/v1";
import { logger } from "firebase-functions";

initializeApp();
const db = getFirestore();

setGlobalOptions({ region: "europe-west1", maxInstances: 10 });

const STARTING_CREDITS = 3;
const MIN_PROMPT_LEN = 4;
const VALID_MOODS = ["chill", "energetic", "lofi", "epic", "romantic"];

// ─────────────────────────────────────────────────────────────────────────────
// onUserCreate — seed the profile document (K3 formalizes locale/displayName).
// ─────────────────────────────────────────────────────────────────────────────
export const onUserCreate = functionsV1
  .region("europe-west1")
  .auth.user()
  .onCreate(async (user) => {
    await db.doc(`profiles/${user.uid}`).set({
      displayName: "Misafir",
      locale: "tr",
      credits: STARTING_CREDITS,
      totalCreations: 0,
      isPro: false,
      proExpiresAt: null,
      fcmToken: null,
      createdAt: FieldValue.serverTimestamp(),
    });
    logger.info("profile seeded", { uid: user.uid });
  });

// ─────────────────────────────────────────────────────────────────────────────
// startGeneration — callable. Validates, spends one credit, enqueues a job.
// Mirrors MockGenerationRepository.startGeneration so the client swap is clean.
// ─────────────────────────────────────────────────────────────────────────────
export const startGeneration = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) {
    throw new HttpsError("unauthenticated", "auth-required");
  }

  const prompt = String(request.data?.prompt ?? "").trim();
  const mood = String(request.data?.mood ?? "");

  if (prompt.length < MIN_PROMPT_LEN || !VALID_MOODS.includes(mood)) {
    throw new HttpsError("invalid-argument", "invalid-prompt");
  }

  const profileRef = db.doc(`profiles/${uid}`);
  const genRef = db.collection("generations").doc();

  await db.runTransaction(async (tx) => {
    const snap = await tx.get(profileRef);
    const credits = (snap.data()?.credits as number | undefined) ?? 0;
    if (!snap.exists || credits <= 0) {
      // resource-exhausted → client maps to GenerationFailure.noCredits.
      throw new HttpsError("resource-exhausted", "no-credits");
    }

    tx.update(profileRef, { credits: FieldValue.increment(-1) });
    tx.set(genRef, {
      uid,
      prompt,
      mood,
      status: "queued",
      coverSeed: coverSeed(prompt, mood),
      trackUrl: null,
      durationSec: null,
      title: null,
      error: null,
      createdAt: FieldValue.serverTimestamp(),
      updatedAt: FieldValue.serverTimestamp(),
    });
  });

  return { id: genRef.id, status: "queued" };
});

// ─────────────────────────────────────────────────────────────────────────────
// onGenerationCreated — faux processor. Walks queued → processing → ready,
// standing in for the real audio backend until it lands. (Emulator awaits the
// returned promise, so the timed transitions actually fire.)
// ─────────────────────────────────────────────────────────────────────────────
export const onGenerationCreated = onDocumentCreated(
  "generations/{id}",
  async (event) => {
    const ref = event.data?.ref;
    const data = event.data?.data();
    if (!ref || !data || data.status !== "queued") return;

    await sleep(800);
    await ref.update({
      status: "processing",
      updatedAt: FieldValue.serverTimestamp(),
    });

    await sleep(2500);
    const mood = String(data.mood);
    const seed = hash(String(data.coverSeed));
    const pool = TITLES[mood] ?? ["Vibe"];
    await ref.update({
      status: "ready",
      title: pool[seed % pool.length],
      durationSec: DURATIONS[seed % DURATIONS.length],
      // Real, streamable demo audio (mirrors MockGenerationRepository) so the
      // just_audio player actually plays on the Firebase backend too. The fake
      // `asset://` scheme was unplayable ("no playable URL"). Real generated
      // audio replaces this in K16.
      trackUrl: DEMO_TRACKS[seed % DEMO_TRACKS.length],
      updatedAt: FieldValue.serverTimestamp(),
    });

    await db
      .doc(`profiles/${data.uid}`)
      .update({ totalCreations: FieldValue.increment(1) });
  }
);

// ─────────────────────────────────────────────────────────────────────────────
// onGenerationStatusChange — FCM push when a job becomes ready (K9).
// Discipline (MASTER_PLAN §3): event-driven only (processing → ready), localized
// TR/EN text, and at most DAILY_PUSH_LIMIT pushes per user per day — overflow is
// logged silently, never sent. The daily counter lives on profiles/{uid}.pushQuota
// and is reserved inside a transaction so concurrent jobs can't exceed the cap.
// ─────────────────────────────────────────────────────────────────────────────
const DAILY_PUSH_LIMIT = 5;

export const onGenerationStatusChange = onDocumentUpdated(
  "generations/{id}",
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (!before || !after) return;
    if (!(before.status === "processing" && after.status === "ready")) return;

    const uid = String(after.uid ?? "");
    if (!uid) return;
    const generationId = event.params.id;
    const profileRef = db.doc(`profiles/${uid}`);
    const today = utcDay();

    // Reserve a slot under the per-user daily limit, then send. Returns null
    // (no send) when there's no token or the cap is already reached.
    const reserved = await db.runTransaction(async (tx) => {
      const snap = await tx.get(profileRef);
      if (!snap.exists) return null;

      const data = snap.data() ?? {};
      const token = (data.fcmToken as string | null) ?? null;
      if (!token) return null;

      const quota = (data.pushQuota as { day?: string; count?: number }) ?? {};
      const count = quota.day === today ? quota.count ?? 0 : 0;
      if (count >= DAILY_PUSH_LIMIT) {
        logger.info("push skipped: daily limit reached", { uid, count });
        return null;
      }

      tx.update(profileRef, { pushQuota: { day: today, count: count + 1 } });
      return { token, locale: String(data.locale ?? "tr") };
    });

    if (!reserved) return;

    const text = PUSH_TEXT[reserved.locale] ?? PUSH_TEXT.tr;
    try {
      await getMessaging().send({
        token: reserved.token,
        notification: { title: text.title, body: text.body },
        // Client reads `generationId` to open the matching track/player.
        data: { type: "generation_ready", generationId },
      });
      logger.info("push sent", { uid, generationId });
    } catch (err) {
      logger.warn("push send failed", { uid, err: String(err) });
    }
  }
);

// ─────────────────────────────────────────────────────────────────────────────
// setFcmToken — callable. Persist the client's FCM token to profiles/{uid}.
// The client requests permission just before its first generation, then calls
// this (and again on every token refresh). K9 reads fcmToken to send pushes.
// ─────────────────────────────────────────────────────────────────────────────
export const setFcmToken = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError("unauthenticated", "auth-required");

  const token = String(request.data?.token ?? "").trim();
  if (!token) throw new HttpsError("invalid-argument", "token-required");

  await db.doc(`profiles/${uid}`).set({ fcmToken: token }, { merge: true });
  logger.info("fcmToken set", { uid });
  return { ok: true };
});

// ─────────────────────────────────────────────────────────────────────────────
// setLocale — callable. Seeds profiles/{uid}.locale from the device locale
// (onUserCreate can't see it, so the client reports it after sign-in). merge so
// it composes with the profile the auth trigger seeds.
// ─────────────────────────────────────────────────────────────────────────────
const VALID_LOCALES = ["tr", "en"];

export const setLocale = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError("unauthenticated", "auth-required");

  const locale = String(request.data?.locale ?? "").trim();
  if (!VALID_LOCALES.includes(locale)) {
    throw new HttpsError("invalid-argument", "invalid-locale");
  }

  await db.doc(`profiles/${uid}`).set({ locale }, { merge: true });
  logger.info("locale set", { uid, locale });
  return { ok: true };
});

// ─────────────────────────────────────────────────────────────────────────────
// setDisplayName — callable. Lets the (anonymous) user rename their profile.
// Writes are server-side per firestore.rules; the client observes the change
// through the live profiles/{uid} snapshot.
// ─────────────────────────────────────────────────────────────────────────────
const MAX_DISPLAY_NAME = 40;

export const setDisplayName = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError("unauthenticated", "auth-required");

  const displayName = String(request.data?.displayName ?? "").trim();
  if (displayName.length < 1 || displayName.length > MAX_DISPLAY_NAME) {
    throw new HttpsError("invalid-argument", "invalid-display-name");
  }

  await db.doc(`profiles/${uid}`).set({ displayName }, { merge: true });
  logger.info("displayName set", { uid });
  return { ok: true };
});

// ─────────────────────────────────────────────────────────────────────────────
// goPro — callable. Grants the Pro entitlement (unlimited credits). Mock upgrade
// for the T3 paywall; real billing/receipt validation is out of scope.
// ─────────────────────────────────────────────────────────────────────────────
export const goPro = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError("unauthenticated", "auth-required");

  await db.doc(`profiles/${uid}`).set({ isPro: true }, { merge: true });
  logger.info("goPro", { uid });
  return { ok: true };
});

// ─────────────────────────────────────────────────────────────────────────────
// addCredits — callable. Adds one-off credits (credit-pack purchase, T3). Mock
// upgrade; real billing is out of scope.
// ─────────────────────────────────────────────────────────────────────────────
const MAX_CREDIT_PACK = 30;

export const addCredits = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError("unauthenticated", "auth-required");

  const count = Number(request.data?.count ?? 0);
  if (!Number.isInteger(count) || count <= 0 || count > MAX_CREDIT_PACK) {
    throw new HttpsError("invalid-argument", "invalid-credit-count");
  }

  await db
    .doc(`profiles/${uid}`)
    .update({ credits: FieldValue.increment(count) });
  logger.info("addCredits", { uid, count });
  return { ok: true };
});

// ─────────────────────────────────────────────────────────────────────────────
// expireSubscriptions — onSchedule (daily). Flips isPro=false for every profile
// whose timed Pro has lapsed (isPro==true && proExpiresAt < now). Permanent
// grants (proExpiresAt==null, the mock goPro) are never matched by the range
// query, so they never expire. Idempotent: already-expired profiles drop out of
// the query on the next run. Needs Blaze (Cloud Scheduler) and the composite
// index in firestore.indexes.json. (K12.2)
// ─────────────────────────────────────────────────────────────────────────────
const EXPIRE_BATCH_SIZE = 450; // under Firestore's 500-write batch limit

export const expireSubscriptions = onSchedule(
  { schedule: "every day 03:00", timeZone: "Europe/Istanbul" },
  async () => {
    const now = Timestamp.now();
    const due = await db
      .collection("profiles")
      .where("isPro", "==", true)
      .where("proExpiresAt", "<", now)
      .get();

    if (due.empty) {
      logger.info("expireSubscriptions: none due");
      return;
    }

    let batch = db.batch();
    let pending = 0;
    for (const doc of due.docs) {
      batch.update(doc.ref, { isPro: false });
      if (++pending === EXPIRE_BATCH_SIZE) {
        await batch.commit();
        batch = db.batch();
        pending = 0;
      }
    }
    if (pending > 0) await batch.commit();

    logger.info("expireSubscriptions: expired", { count: due.size });
  }
);

// ─────────────────────────────────────────────────────────────────────────────
// redeemPromoCode — callable. Redeems a `promoCodes/{code}` document for credits
// or timed Pro, atomically. The transaction checks existence / expiry / usage
// cap / per-user-once, then grants the reward, bumps `uses`, and records the
// redemption under `profiles/{uid}/redeemedCodes/{code}` so the same code can't
// be claimed twice. `promoCodes` is console-managed and client-deny per the
// rules. (K12.3)
//
// Errors: not-found (code/profile missing), failed-precondition (expired /
// exhausted / already redeemed / misconfigured), invalid-argument (bad format).
// ─────────────────────────────────────────────────────────────────────────────
const PROMO_CODE_RE = /^[A-Z0-9]{3,32}$/;
const MS_PER_DAY = 86_400_000;

export const redeemPromoCode = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError("unauthenticated", "auth-required");

  const code = String(request.data?.code ?? "")
    .trim()
    .toUpperCase();
  if (!PROMO_CODE_RE.test(code)) {
    throw new HttpsError("invalid-argument", "invalid-code");
  }

  const codeRef = db.doc(`promoCodes/${code}`);
  const profileRef = db.doc(`profiles/${uid}`);
  const redemptionRef = profileRef.collection("redeemedCodes").doc(code);

  const reward = await db.runTransaction(async (tx) => {
    // All reads first (Firestore transaction rule), then all writes.
    const [codeSnap, profileSnap, redemptionSnap] = await Promise.all([
      tx.get(codeRef),
      tx.get(profileRef),
      tx.get(redemptionRef),
    ]);

    if (!codeSnap.exists) throw new HttpsError("not-found", "code-not-found");
    if (!profileSnap.exists) {
      throw new HttpsError("not-found", "profile-not-found");
    }

    const promo = codeSnap.data() ?? {};
    const now = Timestamp.now();

    const expiresAt = promo.expiresAt as Timestamp | undefined;
    if (expiresAt && expiresAt.toMillis() <= now.toMillis()) {
      throw new HttpsError("failed-precondition", "code-expired");
    }

    const uses = (promo.uses as number | undefined) ?? 0;
    const maxUses = promo.maxUses as number | undefined;
    if (maxUses != null && uses >= maxUses) {
      throw new HttpsError("failed-precondition", "code-exhausted");
    }

    const perUserOnce = (promo.perUserOnce as boolean | undefined) ?? true;
    if (perUserOnce && redemptionSnap.exists) {
      throw new HttpsError("failed-precondition", "code-already-redeemed");
    }

    const type = String(promo.type ?? "");
    let grant: { type: string; credits?: number; proDays?: number };

    if (type === "credits") {
      const credits = Number(promo.credits ?? 0);
      if (!Number.isInteger(credits) || credits <= 0) {
        throw new HttpsError("failed-precondition", "code-misconfigured");
      }
      tx.update(profileRef, { credits: FieldValue.increment(credits) });
      grant = { type, credits };
    } else if (type === "pro") {
      const proDays = Number(promo.proDays ?? 0);
      if (!Number.isInteger(proDays) || proDays <= 0) {
        throw new HttpsError("failed-precondition", "code-misconfigured");
      }
      // Stack onto an active subscription: extend from the later of now or the
      // current expiry so redeeming early doesn't waste remaining days.
      const current = profileSnap.data()?.proExpiresAt as Timestamp | undefined;
      const base =
        current && current.toMillis() > now.toMillis() ? current : now;
      const next = Timestamp.fromMillis(base.toMillis() + proDays * MS_PER_DAY);
      tx.update(profileRef, { isPro: true, proExpiresAt: next });
      grant = { type, proDays };
    } else {
      throw new HttpsError("failed-precondition", "code-misconfigured");
    }

    tx.update(codeRef, { uses: FieldValue.increment(1) });
    tx.set(redemptionRef, { redeemedAt: FieldValue.serverTimestamp() });
    return grant;
  });

  logger.info("redeemPromoCode", { uid, code, reward });
  return reward;
});

// ─────────────────────────────────────────────────────────────────────────────
// toggleFavorite — callable. Flips generations/{id}.favorite for the owner.
// Writes are server-side per firestore.rules (client write is denied), so the
// star lives behind this callable. The change lands on the user's live
// `generations` snapshot, which updates the heart icon. (K14.1)
//
// Errors: not-found (generation missing), permission-denied (not the owner).
// ─────────────────────────────────────────────────────────────────────────────
export const toggleFavorite = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError("unauthenticated", "auth-required");

  const id = String(request.data?.id ?? "").trim();
  if (!id) throw new HttpsError("invalid-argument", "id-required");

  const genRef = db.doc(`generations/${id}`);

  const favorite = await db.runTransaction(async (tx) => {
    const snap = await tx.get(genRef);
    if (!snap.exists) throw new HttpsError("not-found", "generation-not-found");
    if (snap.data()?.uid !== uid) {
      throw new HttpsError("permission-denied", "not-owner");
    }
    const next = !((snap.data()?.favorite as boolean | undefined) ?? false);
    tx.update(genRef, { favorite: next });
    return next;
  });

  logger.info("toggleFavorite", { uid, id, favorite });
  return { favorite };
});

// ─────────────────────────────────────────────────────────────────────────────
// shareGeneration — callable. Publishes a ready generation as a public
// `shared/{shareId}` document and returns a shareable link. Only the owner can
// share, and only a `ready` track (a queued/failed job has no playable URL).
// Idempotent: the first share stamps `shareId` back onto the generation, so
// re-sharing returns the same link instead of creating duplicates. (K14.2)
//
// ⚠️ `shared/{id}` is world-readable (see firestore.rules), so `trackUrl` goes
// public. Mock `asset://`/demo URLs are safe; real generated audio (K16) must
// move to a Storage signed / short-lived URL before it's copied here.
//
// Errors: not-found, permission-denied (not the owner), failed-precondition
// (not ready yet).
// ─────────────────────────────────────────────────────────────────────────────
const SHARE_BASE_URL = "https://vibecraft.app/s";

export const shareGeneration = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError("unauthenticated", "auth-required");

  const id = String(request.data?.id ?? "").trim();
  if (!id) throw new HttpsError("invalid-argument", "id-required");

  const genRef = db.doc(`generations/${id}`);

  const shareId = await db.runTransaction(async (tx) => {
    const snap = await tx.get(genRef);
    if (!snap.exists) throw new HttpsError("not-found", "generation-not-found");

    const gen = snap.data() ?? {};
    if (gen.uid !== uid) {
      throw new HttpsError("permission-denied", "not-owner");
    }
    if (gen.status !== "ready") {
      throw new HttpsError("failed-precondition", "not-ready");
    }

    // Reuse the existing share if this track was already published.
    const existing = gen.shareId as string | undefined;
    if (existing) return existing;

    const sharedRef = db.collection("shared").doc();
    tx.set(sharedRef, {
      ownerUid: uid,
      generationId: id,
      title: gen.title ?? null,
      prompt: gen.prompt ?? null,
      mood: gen.mood ?? null,
      coverSeed: gen.coverSeed ?? null,
      trackUrl: gen.trackUrl ?? null,
      durationSec: gen.durationSec ?? null,
      createdAt: FieldValue.serverTimestamp(),
    });
    tx.update(genRef, { shareId: sharedRef.id });
    return sharedRef.id;
  });

  const url = `${SHARE_BASE_URL}/${shareId}`;
  logger.info("shareGeneration", { uid, id, shareId });
  return { shareId, url };
});

// ─────────────────────────────────────────────────────────────────────────────
// dailyChallenge — onSchedule (daily). Writes `challenges/{YYYY-MM-DD}` with the
// day's prompt theme so Home can surface a "theme of the day" that nudges users
// to create. Selection is deterministic by UTC day index, so it rotates through
// the curated pool and is identical no matter when (or how often) the job runs —
// re-running the same day just rewrites the same doc (idempotent).
//
// `challenges/{date}` is read-only to signed-in clients (see firestore.rules);
// only this function (admin SDK) writes it. Needs Blaze (Cloud Scheduler). (K15.1)
// ─────────────────────────────────────────────────────────────────────────────
interface Challenge {
  theme: string;
  mood: string;
  title: { tr: string; en: string };
  prompt: { tr: string; en: string };
}

const CHALLENGE_POOL: Challenge[] = [
  {
    theme: "rainy-window",
    mood: "lofi",
    title: { tr: "Yağmurlu Pencere", en: "Rainy Window" },
    prompt: {
      tr: "camda yağmur damlaları, sıcak bir kahve ve eski bir plak",
      en: "raindrops on the glass, warm coffee and an old vinyl record",
    },
  },
  {
    theme: "midnight-drive",
    mood: "energetic",
    title: { tr: "Gece Yarısı Sürüşü", en: "Midnight Drive" },
    prompt: {
      tr: "boş otobanda neon ışıkları, hızlanan bir gece sürüşü",
      en: "neon lights on an empty highway, an accelerating night drive",
    },
  },
  {
    theme: "first-light",
    mood: "chill",
    title: { tr: "İlk Işık", en: "First Light" },
    prompt: {
      tr: "şafak sökerken sahilde yavaşça uyanan bir sabah",
      en: "a morning slowly waking on the shore as dawn breaks",
    },
  },
  {
    theme: "final-act",
    mood: "epic",
    title: { tr: "Son Perde", en: "Final Act" },
    prompt: {
      tr: "yükselen davullar ve korolar eşliğinde zaferle biten bir mücadele",
      en: "a struggle ending in triumph with rising drums and choirs",
    },
  },
  {
    theme: "love-letter",
    mood: "romantic",
    title: { tr: "Aşk Mektubu", en: "Love Letter" },
    prompt: {
      tr: "mum ışığında yazılan, yumuşak piyanolu bir aşk mektubu",
      en: "a love letter written by candlelight with soft piano",
    },
  },
  {
    theme: "city-rooftop",
    mood: "chill",
    title: { tr: "Şehir Çatısı", en: "City Rooftop" },
    prompt: {
      tr: "gün batarken şehrin çatısında esen serin bir rüzgar",
      en: "a cool breeze on a city rooftop as the sun sets",
    },
  },
  {
    theme: "arcade-night",
    mood: "energetic",
    title: { tr: "Atari Gecesi", en: "Arcade Night" },
    prompt: {
      tr: "renkli ışıklar ve sentezleyiciyle dolu bir 80'ler atari salonu",
      en: "an 80s arcade full of colored lights and synthesizers",
    },
  },
  {
    theme: "forest-rain",
    mood: "lofi",
    title: { tr: "Orman Yağmuru", en: "Forest Rain" },
    prompt: {
      tr: "sessiz bir ormanda yapraklara düşen yağmurun huzuru",
      en: "the calm of rain falling on leaves in a quiet forest",
    },
  },
];

// Runs early in the UTC day and keys the doc by the SAME UTC day the client
// queries, so the date never drifts. (Istanbul midnight is the previous UTC day,
// which would mis-stamp the doc — hence UTC here, not Europe/Istanbul.)
export const dailyChallenge = onSchedule(
  { schedule: "every day 00:10", timeZone: "Etc/UTC" },
  async () => {
    const date = utcDay();
    const dayIndex = Math.floor(Date.now() / MS_PER_DAY);
    const pick = CHALLENGE_POOL[dayIndex % CHALLENGE_POOL.length];

    await db.doc(`challenges/${date}`).set({
      date,
      theme: pick.theme,
      mood: pick.mood,
      title: pick.title,
      prompt: pick.prompt,
      createdAt: FieldValue.serverTimestamp(),
    });

    logger.info("dailyChallenge", { date, theme: pick.theme });
  }
);

// ── helpers ──────────────────────────────────────────────────────────────────

/** Localized push copy. `ready` body is fixed by MASTER_PLAN K9. */
const PUSH_TEXT: Record<string, { title: string; body: string }> = {
  tr: { title: "vibecraft", body: "🎵 Şarkın hazır! Dinlemek için dokun." },
  en: { title: "vibecraft", body: "🎵 Your track is ready! Tap to listen." },
};

/** UTC calendar day (YYYY-MM-DD) — the bucket key for the daily push counter. */
function utcDay(): string {
  return new Date().toISOString().slice(0, 10);
}

const TITLES: Record<string, string[]> = {
  chill: ["İlk Işık", "Sahil Esintisi", "Pus"],
  energetic: ["Gece Sürüşü", "Neon Kalp", "Kıvılcım"],
  lofi: ["Yağmur Sonrası", "Geç Saat", "Kaset"],
  epic: ["Zafer", "Yükseliş", "Son Perde"],
  romantic: ["Yakın", "Mektup", "Akşam Vakti"],
};

const DURATIONS = [118, 134, 142, 151, 167];

/** Real streamable demo tracks (mirror MockGenerationRepository) until K16 ships
 *  real generated audio. http(s) so just_audio can actually play them. */
const DEMO_TRACKS = [
  "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3",
  "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3",
  "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3",
  "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-5.mp3",
  "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-8.mp3",
  "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-9.mp3",
];

function sleep(ms: number): Promise<void> {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

/** Deterministic non-negative 32-bit hash (mirrors the client's seed usage). */
function hash(input: string): number {
  let h = 0;
  for (let i = 0; i < input.length; i++) {
    h = (h << 5) - h + input.charCodeAt(i);
    h |= 0;
  }
  return Math.abs(h);
}

/** Stable seed string for the procedural cover (prompt + mood). */
function coverSeed(prompt: string, mood: string): string {
  return `${mood}-${hash(`${prompt}|${mood}`)}`;
}
