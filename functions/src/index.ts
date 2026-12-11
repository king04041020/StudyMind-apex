import { initializeApp } from 'firebase-admin/app';
import { getMessaging } from 'firebase-admin/messaging';
import { getAuth } from 'firebase-admin/auth';
import { createHash } from 'node:crypto';
import { FieldValue, getFirestore } from 'firebase-admin/firestore';
import { defineSecret, defineString } from 'firebase-functions/params';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { onSchedule } from 'firebase-functions/v2/scheduler';
import { Timestamp } from 'firebase-admin/firestore';

initializeApp();
const db = getFirestore();
const geminiApiKey = defineSecret('GEMINI_API_KEY');
const founderUid = defineString('STUDYMIND_FOUNDER_UID');

function requireUser(request: { auth?: { uid: string } }) {
  if (!request.auth?.uid) throw new HttpsError('unauthenticated', 'Connexion requise.');
  return request.auth.uid;
}

function requireFounder(uid: string) {
  if (!founderUid.value() || uid !== founderUid.value()) {
    throw new HttpsError('permission-denied', 'Action réservée au fondateur.');
  }
}

export const generateStudyContent = onCall(
  { secrets: [geminiApiKey], timeoutSeconds: 120, memory: '512MiB', enforceAppCheck: false },
  async (request) => {
    const uid = requireUser(request);
    const text = String(request.data?.text ?? '').trim();
    const task = String(request.data?.task ?? 'summary');
    if (text.length < 40 || text.length > 30000) {
      throw new HttpsError('invalid-argument', 'Le texte doit contenir entre 40 et 30 000 caractères.');
    }
    if (!['summary', 'revision', 'quiz', 'explain'].includes(task)) {
      throw new HttpsError('invalid-argument', 'Type de génération non reconnu.');
    }

    const prompt = `Tu es Kavelynt, assistant pédagogique. Réponds en français, clairement et sans inventer.\nTâche: ${task}\nÀ partir du cours ci-dessous, produis uniquement un contenu fidèle au cours, structuré avec titres et listes. Pour quiz, donne 5 questions puis un corrigé séparé.\nCOURS:\n${text}`;
    const response = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=${geminiApiKey.value()}`,
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ contents: [{ parts: [{ text: prompt }] }] }),
      },
    );
    if (!response.ok) {
      console.error('Gemini request failed', response.status, await response.text());
      throw new HttpsError('unavailable', 'Le service pédagogique est temporairement indisponible.');
    }
    const payload = await response.json() as {
      candidates?: Array<{ content?: { parts?: Array<{ text?: string }> } }>;
    };
    const output = payload.candidates?.[0]?.content?.parts?.map((part) => part.text ?? '').join('\n').trim();
    if (!output) throw new HttpsError('internal', 'Aucun contenu généré.');

    await db.collection('users').doc(uid).collection('ai_history').add({
      task, createdAt: FieldValue.serverTimestamp(), inputLength: text.length,
    });
    return { content: output };
  },
);

export const founderUpdateCompanionIdentity = onCall(async (request) => {
  const uid = requireUser(request);
  requireFounder(uid);
  const targetUid = String(request.data?.targetUid ?? '').trim();
  const mascotName = String(request.data?.mascotName ?? '').trim().toUpperCase();
  const guardian = String(request.data?.guardian ?? '').trim();
  const allowedNames = ['NEXAR', 'KAIROS', 'VYRAK', 'KIKO', 'MOKI', 'NYXO', 'KAYN', 'NOVA', 'LYNX'];
  const allowedGuardians = ['Phénix', 'Dragon', 'Griffon'];
  if (!targetUid || !allowedNames.includes(mascotName) || !allowedGuardians.includes(guardian)) {
    throw new HttpsError('invalid-argument', 'Identité de mascotte ou Gardien invalide.');
  }
  await db.collection('users').doc(targetUid).collection('systemIdentity').doc('main').set({
    mascotName, guardian, updatedAt: FieldValue.serverTimestamp(), updatedBy: uid,
  }, { merge: true });
  await db.collection('adminAudit').add({
    action: 'update_companion_identity', targetUid, actorUid: uid,
    mascotName, guardian, at: FieldValue.serverTimestamp(),
  });
  return { status: 'updated' };
});

 
export const assignCompanionIdentity = onCall(async (request) => {
  const uid = requireUser(request);
  const mascotName = String(request.data?.mascotName ?? '').trim().toUpperCase();
  const allowedNames = ['NEXAR', 'KAIROS', 'VYRAK', 'KIKO', 'MOKI', 'NYXO', 'KAYN', 'NOVA', 'LYNX'];
  if (!allowedNames.includes(mascotName)) {
    throw new HttpsError('invalid-argument', 'Nom de mascotte invalide.');
  }
  const ref = db.collection('users').doc(uid).collection('systemIdentity').doc('main');
  const guardians = ['Phénix', 'Dragon', 'Griffon'];
  const guardian = guardians[Math.floor(Math.random() * guardians.length)];
  await db.runTransaction(async (transaction) => {
    const existing = await transaction.get(ref);
    if (existing.exists) throw new HttpsError('already-exists', 'Ton Gardien et le nom de ta mascotte sont déjà attribués.');
    transaction.create(ref, {
      mascotName, guardian, assignedAt: FieldValue.serverTimestamp(), schemaVersion: 1,
    });
  });
  return { mascotName, guardian };
});


async function dispatchGlobalAnnouncement(announcementId: string, data: Record<string, unknown>) {
  const tokenDocs = await db.collectionGroup('pushTokens').get();
  const tokenEntries = tokenDocs.docs
    .map((doc) => ({ ref: doc.ref, token: String(doc.data().token ?? '') }))
    .filter((entry) => entry.token.length >= 20);
  let sent = 0;
  let failed = 0;

  for (let offset = 0; offset < tokenEntries.length; offset += 500) {
    const batch = tokenEntries.slice(offset, offset + 500);
    const response = await getMessaging().sendEachForMulticast({
      tokens: batch.map((entry) => entry.token),
      notification: {
        title: String(data.founderName || 'Fondateur'),
        body: String(data.message || ''),
      },
      data: {
        announcementId,
        founderName: String(data.founderName || 'Fondateur'),
        announcementType: String(data.announcementType || 'message'),
        route: '/notifications',
      },
      android: { priority: 'high', notification: { channelId: 'fcm_fallback_notification_channel', sound: 'default' } },
      apns: { payload: { aps: { sound: 'default' } } },
      webpush: {
        notification: {
          title: String(data.founderName || 'Fondateur'),
          body: String(data.message || ''),
          icon: 'icons/Icon-192.png',
          tag: 'kavelynt-announcement-' + announcementId,
        },
      },
    });
    sent += response.successCount;
    failed += response.failureCount;
    const removals: Promise<unknown>[] = [];
    response.responses.forEach((item, index) => {
      if (!item.success && ['messaging/registration-token-not-registered', 'messaging/invalid-registration-token'].includes(item.error?.code ?? '')) {
        removals.push(batch[index].ref.delete());
      }
    });
    await Promise.all(removals);
  }

  await db.collection('systemAnnouncements').doc(announcementId).set({
    pushStatus: 'sent',
    pushSentCount: sent,
    pushFailedCount: failed,
    pushSentAt: FieldValue.serverTimestamp(),
  }, { merge: true });
  return { sent, failed };
}

export const registerPushToken = onCall(async (request) => {
  const uid = requireUser(request);
  const token = String(request.data?.token ?? '').trim();
  const platform = String(request.data?.platform ?? '').trim().toLowerCase();
  if (token.length < 20 || token.length > 4096 || !['web', 'android', 'ios', 'macos', 'windows', 'linux', 'fuchsia'].includes(platform)) {
    throw new HttpsError('invalid-argument', 'Jeton de notification ou plateforme invalide.');
  }
  const tokenId = createHash('sha256').update(token).digest('hex');
  await db.collection('users').doc(uid).collection('pushTokens').doc(tokenId).set({
    token,
    platform,
    updatedAt: FieldValue.serverTimestamp(),
  }, { merge: true });
  return { registered: true };
});

export const sendGlobalAnnouncement = onCall(async (request) => {
  const uid = requireUser(request);
  requireFounder(uid);
  const message = String(request.data?.message ?? '').trim();
  const announcementType = String(request.data?.announcementType ?? 'message');
  const startsAtMs = request.data?.startsAt;
  const expiresAtMs = request.data?.expiresAt;
  if (!message || message.length > 1200 || !['message', 'event'].includes(announcementType)) {
    throw new HttpsError('invalid-argument', 'Annonce invalide : le message est obligatoire et limité à 1 200 caractères.');
  }
  const startsAt = typeof startsAtMs === 'number' ? Timestamp.fromMillis(startsAtMs) : null;
  const expiresAt = typeof expiresAtMs === 'number' ? Timestamp.fromMillis(expiresAtMs) : null;
  if (startsAt && expiresAt && expiresAt.toMillis() < startsAt.toMillis()) {
    throw new HttpsError('invalid-argument', 'La date de fin doit suivre la date de début.');
  }

  const profile = await db.collection('users').doc(uid).collection('profile').doc('main').get();
  const profileName = String(profile.data()?.pseudo ?? '').trim();
  const authUser = await getAuth().getUser(uid);
  const founderName = profileName || String(authUser.displayName ?? '').trim();
  if (!founderName) {
    throw new HttpsError('failed-precondition', 'Ajoute un pseudo à ton profil avant de publier une annonce.');
  }

  const ref = db.collection('systemAnnouncements').doc();
  const now = Timestamp.now();
  const scheduled = startsAt != null && startsAt.toMillis() > now.toMillis();
  const announcement = {
    message,
    founderName,
    active: true,
    createdAt: FieldValue.serverTimestamp(),
    createdBy: uid,
    announcementType,
    startsAt,
    expiresAt,
    pushStatus: scheduled ? 'pending' : 'sending',
  };
  await ref.create(announcement);
  if (!scheduled) {
    const delivery = await dispatchGlobalAnnouncement(ref.id, announcement);
    return { announcementId: ref.id, scheduled: false, ...delivery };
  }
  return { announcementId: ref.id, scheduled: true };
});

export const deliverScheduledAnnouncements = onSchedule('every 1 minutes', async () => {
  const due = await db.collection('systemAnnouncements')
    .where('pushStatus', '==', 'pending')
    .where('startsAt', '<=', Timestamp.now())
    .limit(100)
    .get();
  for (const doc of due.docs) {
    const claimed = await db.runTransaction(async (transaction) => {
      const fresh = await transaction.get(doc.ref);
      if (!fresh.exists || fresh.data()?.pushStatus !== 'pending') return false;
      transaction.update(doc.ref, { pushStatus: 'sending' });
      return true;
    });
    if (claimed) await dispatchGlobalAnnouncement(doc.id, doc.data());
  }
});
