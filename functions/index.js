// Push notifications for the dashboard: every device listed in `pushDevices` gets one
// when a lead, visit or project view is recorded, as chosen in `settings/alerts`.
const { initializeApp } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');
const { onDocumentCreated } = require('firebase-functions/v2/firestore');
const { setGlobalOptions } = require('firebase-functions/v2');
const logger = require('firebase-functions/logger');
const { leadMessage, visitMessage, projectViewMessage } = require('./messages');

initializeApp();

// Next to the database (eur3). One instance at most: a portfolio never needs more, and it caps the cost.
setGlobalOptions({ region: 'europe-west1', maxInstances: 1, memory: '256MiB' });

/** Where a notification opens. The dashboard is part of the site. */
const DASHBOARD = '/admin';

const UNREGISTERED = new Set([
  'messaging/registration-token-not-registered',
  'messaging/invalid-registration-token',
  'messaging/invalid-argument',
]);

async function wanted(setting) {
  const snapshot = await getFirestore().doc('settings/alerts').get();
  const defaults = { leads: true, visits: false, projectViews: false };
  const value = snapshot.exists ? snapshot.get(setting) : undefined;
  return typeof value === 'boolean' ? value : defaults[setting];
}

async function sendToDevices({ title, body, tag }) {
  const devices = await getFirestore().collection('pushDevices').get();
  if (devices.empty) return;
  const tokens = devices.docs.map((doc) => doc.id);
  const response = await getMessaging().sendEachForMulticast({
    tokens,
    notification: { title, body },
    data: { tag, link: DASHBOARD },
    webpush: {
      // The same tag as the open dashboard uses, so the two never show twice
      notification: { tag, icon: '/icons/Icon-192.png', badge: '/icons/Icon-192.png' },
      fcmOptions: { link: DASHBOARD },
    },
    android: { priority: 'high', notification: { tag } },
  });

  // Devices that unsubscribed or cleared the site's data: stop sending to them
  const stale = response.responses.flatMap((result, i) => (!result.success && UNREGISTERED.has(result.error?.code) ? [tokens[i]] : []));
  await Promise.all(stale.map((token) => getFirestore().doc(`pushDevices/${token}`).delete()));
  logger.info(`Sent "${title}" to ${response.successCount} of ${tokens.length} devices, removed ${stale.length}`);
}

exports.notifyLead = onDocumentCreated('leads/{id}', async (event) => {
  if (!event.data || !(await wanted('leads'))) return;
  await sendToDevices(leadMessage(event.params.id, event.data.data()));
});

exports.notifyVisit = onDocumentCreated('visits/{id}', async (event) => {
  if (!event.data || !(await wanted('visits'))) return;
  await sendToDevices(visitMessage(event.params.id, event.data.data()));
});

exports.notifyProjectView = onDocumentCreated('projectViews/{id}', async (event) => {
  if (!event.data || !(await wanted('projectViews'))) return;
  await sendToDevices(projectViewMessage(event.params.id, event.data.data()));
});
