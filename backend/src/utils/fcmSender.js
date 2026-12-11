const { JWT } = require('google-auth-library');
const db = require('../config/db');

const FCM_SCOPE = 'https://www.googleapis.com/auth/firebase.messaging';
const RESERVED_FCM_KEYS = new Set([
  'from',
  'message_type',
  'notification',
  'collapse_key',
]);

let ensureTablePromise = null;
let cachedJwtClient = null;
let cachedCredentialKey = null;
let warnedMissingCreds = false;

function stripSurroundingQuotes(value) {
  if (typeof value !== 'string') return '';
  const trimmed = value.trim();
  if (
    (trimmed.startsWith('"') && trimmed.endsWith('"')) ||
    (trimmed.startsWith("'") && trimmed.endsWith("'"))
  ) {
    return trimmed.slice(1, -1);
  }
  return trimmed;
}

function normalizePrivateKey(rawKey) {
  const unquoted = stripSurroundingQuotes(rawKey);
  return unquoted.replace(/\\n/g, '\n').trim();
}

function resolveFirebaseCredentials() {
  const rawJsonEnv = stripSurroundingQuotes(
    process.env.FIREBASE_SERVICE_ACCOUNT_JSON || ''
  );

  if (rawJsonEnv) {
    try {
      const jsonText = rawJsonEnv.startsWith('{')
        ? rawJsonEnv
        : Buffer.from(rawJsonEnv, 'base64').toString('utf8');
      const parsed = JSON.parse(jsonText);
      const projectId =
        parsed.project_id || stripSurroundingQuotes(process.env.FIREBASE_PROJECT_ID || '');
      const clientEmail = parsed.client_email || '';
      const privateKey = normalizePrivateKey(parsed.private_key || '');
      if (projectId && clientEmail && privateKey) {
        return { projectId, clientEmail, privateKey };
      }
    } catch (err) {
      console.error('[FCM] Gagal parsing FIREBASE_SERVICE_ACCOUNT_JSON:', err.message);
    }
  }

  const projectId = stripSurroundingQuotes(process.env.FIREBASE_PROJECT_ID || '');
  const clientEmail = stripSurroundingQuotes(process.env.FIREBASE_CLIENT_EMAIL || '');
  const privateKey = normalizePrivateKey(process.env.FIREBASE_PRIVATE_KEY || '');

  if (projectId && clientEmail && privateKey) {
    return { projectId, clientEmail, privateKey };
  }

  return null;
}

async function getAccessToken(creds) {
  const credKey = `${creds.projectId}:${creds.clientEmail}`;
  if (!cachedJwtClient || cachedCredentialKey !== credKey) {
    cachedJwtClient = new JWT({
      email: creds.clientEmail,
      key: creds.privateKey,
      scopes: [FCM_SCOPE],
    });
    cachedCredentialKey = credKey;
  }

  const { token } = await cachedJwtClient.getAccessToken();
  if (!token) {
    throw new Error('OAuth2 access token FCM kosong.');
  }
  return token;
}

function sanitizeFcmData(data = {}) {
  const cleaned = {};
  if (!data || typeof data !== 'object') return cleaned;

  for (const [rawKey, rawValue] of Object.entries(data)) {
    if (rawValue === null || rawValue === undefined) continue;
    const key = String(rawKey).trim();
    const value = String(rawValue).trim();
    if (!key || !value) continue;

    const lowerKey = key.toLowerCase();
    if (
      RESERVED_FCM_KEYS.has(lowerKey) ||
      lowerKey.startsWith('google.') ||
      lowerKey.startsWith('gcm.')
    ) {
      continue;
    }
    cleaned[key] = value;
  }
  return cleaned;
}

/**
 * Memastikan tabel Perangkat_Notifikasi tersedia di MySQL/TiDB.
 */
async function ensureDeviceTable() {
  if (!ensureTablePromise) {
    ensureTablePromise = db
      .query(
        `CREATE TABLE IF NOT EXISTS Perangkat_Notifikasi (
          fid VARCHAR(255) NOT NULL PRIMARY KEY,
          id_pengguna VARCHAR(50) NOT NULL,
          platform VARCHAR(30) DEFAULT 'android',
          updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
          INDEX idx_perangkat_pengguna (id_pengguna)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4`
      )
      .catch((err) => {
        ensureTablePromise = null;
        throw err;
      });
  }
  return ensureTablePromise;
}

/**
 * Menyimpan atau memperbarui pasangan FID <-> id_pengguna.
 */
async function registerUserDevice(idPengguna, fid, platform = 'android') {
  if (!idPengguna || !fid) return;
  await ensureDeviceTable();
  const cleanPlatform = String(platform || 'android').trim().slice(0, 30) || 'android';
  await db.query(
    `INSERT INTO Perangkat_Notifikasi (fid, id_pengguna, platform)
     VALUES (?, ?, ?)
     ON DUPLICATE KEY UPDATE
       id_pengguna = VALUES(id_pengguna),
       platform = VALUES(platform),
       updated_at = CURRENT_TIMESTAMP`,
    [String(fid).trim(), String(idPengguna).trim(), cleanPlatform]
  );
}

/**
 * Menghapus FID perangkat saat user logout atau FID sudah kedaluwarsa.
 */
async function unregisterUserDevice(fid, idPengguna = null) {
  if (!fid) return;
  await ensureDeviceTable();
  const cleanFid = String(fid).trim();
  if (idPengguna) {
    await db.query(
      'DELETE FROM Perangkat_Notifikasi WHERE fid = ? AND id_pengguna = ?',
      [cleanFid, String(idPengguna).trim()]
    );
  } else {
    await db.query('DELETE FROM Perangkat_Notifikasi WHERE fid = ?', [cleanFid]);
  }
}

function isUnregisteredFcmResponse(status, bodyText) {
  if (status === 404) return true;
  return bodyText.includes('UNREGISTERED') || bodyText.includes('NOT_FOUND');
}

/**
 * Mengirim push notification FCM HTTP v1 ke seluruh perangkat (FID) milik `idPengguna`.
 * Tidak pernah melempar exception agar tidak menggagalkan transaksi utama.
 */
async function sendPushToUser(idPengguna, { title, body, data = {}, dataOnly = false } = {}) {
  try {
    if (!idPengguna) return { skipped: true, sent: 0 };

    const creds = resolveFirebaseCredentials();
    if (!creds) {
      if (!warnedMissingCreds) {
        warnedMissingCreds = true;
        console.warn(
          '[FCM] Kredensial Firebase belum dikonfigurasi (FIREBASE_PROJECT_ID, FIREBASE_CLIENT_EMAIL, FIREBASE_PRIVATE_KEY). Pengiriman push dilewati.'
        );
      }
      return { skipped: true, sent: 0 };
    }

    await ensureDeviceTable();
    const [rows] = await db.query(
      'SELECT fid FROM Perangkat_Notifikasi WHERE id_pengguna = ?',
      [String(idPengguna).trim()]
    );

    if (!rows || rows.length === 0) {
      return { sent: 0 };
    }

    const accessToken = await getAccessToken(creds);
    const endpoint = `https://fcm.googleapis.com/v1/projects/${creds.projectId}/messages:send`;
    const stringData = sanitizeFcmData(data);
    const cleanTitle = String(title || 'Notifikasi MyTeam').trim();
    const cleanBody = String(body || '').trim();

    const results = await Promise.allSettled(
      rows.map(async (row) => {
        const fid = row.fid;
        const messageData = dataOnly
          ? sanitizeFcmData({
              ...stringData,
              title: cleanTitle,
              body: cleanBody,
            })
          : stringData;

        const payload = dataOnly
          ? {
              message: {
                fid,
                data: messageData,
                android: {
                  priority: 'HIGH',
                },
              },
            }
          : {
              message: {
                fid,
                notification: {
                  title: cleanTitle,
                  body: cleanBody,
                },
                data: messageData,
                android: {
                  priority: 'HIGH',
                  notification: {
                    sound: 'default',
                  },
                },
              },
            };

        const response = await fetch(endpoint, {
          method: 'POST',
          headers: {
            Authorization: `Bearer ${accessToken}`,
            'Content-Type': 'application/json',
          },
          body: JSON.stringify(payload),
          signal: AbortSignal.timeout(5000),
        });

        if (!response.ok) {
          const errText = await response.text();
          if (isUnregisteredFcmResponse(response.status, errText)) {
            await unregisterUserDevice(fid).catch(() => {});
          }
          throw new Error(`HTTP ${response.status}: ${errText}`);
        }

        return fid;
      })
    );

    const sent = results.filter((r) => r.status === 'fulfilled').length;
    const failed = results.length - sent;
    if (failed > 0) {
      console.warn(
        `[FCM] Terkirim ${sent}/${results.length} perangkat untuk ${idPengguna}.`
      );
    }

    return { sent, failed };
  } catch (err) {
    console.error('[FCM] Gagal mengirim push notification:', err.message);
    return { sent: 0, error: err.message };
  }
}

module.exports = {
  ensureDeviceTable,
  registerUserDevice,
  unregisterUserDevice,
  sendPushToUser,
};
