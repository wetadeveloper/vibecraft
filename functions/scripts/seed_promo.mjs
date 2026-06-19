/**
 * Seed `promoCodes/{CODE}` documents into the real project (K12.3).
 *
 * `promoCodes` is client-deny per firestore.rules, so codes are managed
 * out-of-band — here, or in the Firebase Console. The shape mirrors what
 * `redeemPromoCode` reads: { type, credits|proDays, maxUses, uses, perUserOnce,
 * expiresAt? }.
 *
 * Usage (needs credentials for the target project):
 *   # Option A — service account key:
 *   GOOGLE_APPLICATION_CREDENTIALS=/path/sa.json \
 *     node functions/scripts/seed_promo.mjs vibecraft-2c9a2
 *
 *   # Option B — gcloud Application Default Credentials:
 *   gcloud auth application-default login
 *   node functions/scripts/seed_promo.mjs vibecraft-2c9a2
 *
 * Re-running is safe: documents are merged, and `uses` is only initialized when
 * the doc is first created (existing counters are preserved).
 */
import { initializeApp, applicationDefault } from "firebase-admin/app";
import { getFirestore, FieldValue, Timestamp } from "firebase-admin/firestore";

const projectId = process.argv[2] ?? "vibecraft-2c9a2";

// The codes to seed. Edit freely; keys must match /^[A-Z0-9]{3,32}$/.
const CODES = {
  // 30 days of Pro — the realistic subscription promo.
  VIBEPRO30: {
    type: "pro",
    proDays: 30,
    maxUses: 100,
    perUserOnce: true,
    // Campaign window: valid for 90 days from seeding. Drop to make it endless.
    expiresAt: Timestamp.fromMillis(Date.now() + 90 * 86_400_000),
  },
  // 1 year of Pro — power-user / press code, tighter cap.
  VIBEPRO365: {
    type: "pro",
    proDays: 365,
    maxUses: 20,
    perUserOnce: true,
  },
  // 10 one-off credits — welcome code.
  WELCOME10: {
    type: "credits",
    credits: 10,
    maxUses: 1000,
    perUserOnce: true,
  },
};

initializeApp({ credential: applicationDefault(), projectId });
const db = getFirestore();

for (const [code, fields] of Object.entries(CODES)) {
  const ref = db.doc(`promoCodes/${code}`);
  const snap = await ref.get();
  await ref.set(
    {
      ...fields,
      // Only initialize the usage counter on first create.
      uses: snap.exists ? (snap.data()?.uses ?? 0) : 0,
      createdAt: snap.exists
        ? (snap.data()?.createdAt ?? FieldValue.serverTimestamp())
        : FieldValue.serverTimestamp(),
    },
    { merge: true }
  );
  const desc =
    fields.type === "pro" ? `${fields.proDays} Pro days` : `${fields.credits} credits`;
  console.log(`✓ promoCodes/${code} — ${desc} (maxUses ${fields.maxUses})`);
}

console.log(`\nDone. Seeded ${Object.keys(CODES).length} code(s) into ${projectId}.`);
process.exit(0);
