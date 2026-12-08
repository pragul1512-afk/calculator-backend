const pool = require("../config/database");
const admin = require("firebase-admin");

// Get all messages for normal users
async function getMessages(req, res) {
  try {
    const result = await pool.query(
      `SELECT id, title, body, created_at
       FROM admin_messages
       ORDER BY created_at DESC`
    );

    res.json(result.rows);
  } catch (error) {
    console.error("GET MESSAGES ERROR:", error);

    res.status(500).json({
      error: "Failed to fetch messages",
    });
  }
}

// Send message from admin
async function sendAdminMessage(req, res) {
  try {
    const { title, body } = req.body;

    // Check title and body
    if (!title || !body) {
      return res.status(400).json({
        error: "Title and body are required",
      });
    }

    // Save message in PostgreSQL
    const result = await pool.query(
      `INSERT INTO admin_messages
       (title, body, created_by)
       VALUES ($1, $2, $3)
       RETURNING id, title, body, created_at`,
      [title.trim(), body.trim(), req.user.id]
    );

    const savedMessage = result.rows[0];

    // Get FCM tokens of registered users
    const users = await pool.query(
      `SELECT fcm_token
       FROM users
       WHERE fcm_token IS NOT NULL
       AND fcm_token <> ''`
    );

    const tokens = users.rows
      .map((user) => user.fcm_token)
      .filter(Boolean);

    // Send Firebase notification if users have FCM tokens
    if (tokens.length > 0) {
      try {
        await admin.messaging().sendEachForMulticast({
          tokens: tokens,

          notification: {
            title: title.trim(),
            body: body.trim(),
          },

          data: {
            title: title.trim(),
            body: body.trim(),
            messageId: String(savedMessage.id),
          },

          android: {
            priority: "high",
          },
        });

        console.log(
          `Notification sent to ${tokens.length} registered device(s)`
        );
      } catch (firebaseError) {
        console.error(
          "FIREBASE NOTIFICATION ERROR:",
          firebaseError
        );
      }
    } else {
      console.log("No registered FCM tokens found.");
    }

    res.status(201).json({
      message: "Notification sent successfully",
      data: savedMessage,
    });
  } catch (error) {
    console.error("SEND ADMIN MESSAGE ERROR:", error);

    res.status(500).json({
      error: "Failed to send notification",
    });
  }
}

// Get message history for admin
async function getAdminMessages(req, res) {
  try {
    const result = await pool.query(
      `SELECT m.id, m.title, m.body, m.created_at,
              u.username AS created_by_username
       FROM admin_messages m
       LEFT JOIN users u ON u.id = m.created_by
       ORDER BY m.created_at DESC`
    );

    res.json(result.rows);
  } catch (error) {
    console.error("GET ADMIN MESSAGES ERROR:", error);

    res.status(500).json({
      error: "Failed to fetch admin messages",
    });
  }
}

module.exports = {
  getMessages,
  sendAdminMessage,
  sendMessage: sendAdminMessage,
  getAdminMessages,
};
