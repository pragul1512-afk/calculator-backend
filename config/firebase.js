require("dotenv").config();
const fs = require("fs");
const path = require("path");
const admin = require("firebase-admin");

let firebaseApp = null;

try {
  if (process.env.FIREBASE_SERVICE_ACCOUNT) {
    const serviceAccount = JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT);
    firebaseApp = admin.initializeApp({
      credential: admin.credential.cert(serviceAccount)
    });
    console.log("Firebase Admin SDK initialized successfully");
  } else if (
    process.env.FIREBASE_SERVICE_ACCOUNT_PATH &&
    fs.existsSync(path.resolve(process.cwd(), process.env.FIREBASE_SERVICE_ACCOUNT_PATH))
  ) {
    const serviceAccount = require(
      path.resolve(process.cwd(), process.env.FIREBASE_SERVICE_ACCOUNT_PATH)
    );
    firebaseApp = admin.initializeApp({
      credential: admin.credential.cert(serviceAccount)
    });
    console.log("Firebase Admin SDK initialized successfully from file path");
  } else {
    console.warn("Firebase Admin is not configured. Push notifications are disabled.");
  }
} catch (error) {
  console.error("Firebase initialization error:", error.message);
}

async function sendHistoryUpdateNotification(fcmToken, historyItem, user) {
  const title = "Calculation History Updated";
  const body =
    `Calculation #${historyItem.id} updated: ${historyItem.num1} ${historyItem.operator} ${historyItem.num2} = ${historyItem.result}`;

  if (!firebaseApp || !fcmToken) {
    return {
      sent: false,
      messageToken: null,
      fcmToken: fcmToken || null,
      title,
      body,
      timestamp: new Date().toISOString()
    };
  }

  try {
    const response = await admin.messaging().send({
      token: fcmToken,
      notification: { title, body },
      data: {
        type: "history_update",
        historyId: String(historyItem.id)
      }
    });

    return {
      sent: true,
      messageToken: response,
      fcmToken,
      title,
      body,
      timestamp: new Date().toISOString()
    };
  } catch (error) {
    console.error("Firebase history notification error:", error.message);
    return {
      sent: false,
      messageToken: null,
      fcmToken,
      title,
      body,
      timestamp: new Date().toISOString()
    };
  }
}

async function sendAdminNotification(message) {
  if (!firebaseApp) {
    return {
      sent: false,
      recipients: 0,
      messageToken: null
    };
  }

  const result = await poolForNotifications();
  const tokens = result.rows
    .map((row) => row.fcm_token)
    .filter((token) => token && token.trim());

  if (tokens.length === 0) {
    return {
      sent: false,
      recipients: 0,
      messageToken: null
    };
  }

  let successCount = 0;
  let failureCount = 0;
  const messageIds = [];

  // FCM multicast supports up to 500 registration tokens per request.
  for (let i = 0; i < tokens.length; i += 500) {
    const batch = tokens.slice(i, i + 500);

    try {
      const response = await admin.messaging().sendEachForMulticast({
        tokens: batch,
        notification: {
          title: message.title,
          body: message.body
        },
        data: {
          type: "admin_message",
          messageId: String(message.id),
          title: message.title,
          body: message.body
        }
      });

      successCount += response.successCount;
      failureCount += response.failureCount;

      response.responses.forEach((item) => {
        if (item.success && item.messageId) {
          messageIds.push(item.messageId);
        }
      });
    } catch (error) {
      console.error("Firebase admin notification batch error:", error.message);
      failureCount += batch.length;
    }
  }

  return {
    sent: successCount > 0,
    recipients: successCount,
    failed: failureCount,
    messageToken: messageIds[0] || null
  };
}

// Kept separate so the notification function uses the same database pool
// without creating a circular dependency with config/database.js.
let notificationPool = null;
async function poolForNotifications() {
  if (!notificationPool) {
    const { Pool } = require("pg");
    const connectionString =
      process.env.DATABASE_URL ||
      `postgresql://${process.env.DB_USER || "postgres"}:${encodeURIComponent(process.env.DB_PASSWORD || "ragul")}@${process.env.DB_HOST || "localhost"}:${process.env.DB_PORT || 5432}/${process.env.DB_NAME || "calculator_db"}`;

    notificationPool = new Pool({
      connectionString,
      ssl:
        connectionString.includes("neon.tech") ||
        connectionString.includes("sslmode=require") ||
        process.env.NODE_ENV === "production"
          ? { rejectUnauthorized: false }
          : false
    });
  }
  return notificationPool.query("SELECT fcm_token FROM users WHERE role = 'user' AND fcm_token IS NOT NULL");
}

module.exports = {
  admin,
  sendHistoryUpdateNotification,
  sendAdminNotification
};
