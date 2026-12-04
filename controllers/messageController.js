const pool = require("../config/database");
const { sendAdminNotification } = require("../config/firebase");

async function sendMessage(req, res) {
  try {
    const { title, body } = req.body;

    if (!title || !body) {
      return res.status(400).json({
        error: "Title and message are required"
      });
    }

    const saved = await pool.query(
      `INSERT INTO admin_messages (title, body, created_by)
       VALUES ($1, $2, $3)
       RETURNING id, title, body, created_by, created_at`,
      [title.trim(), body.trim(), req.user.id]
    );

    const message = saved.rows[0];

    const notification = await sendAdminNotification(message);

    res.status(201).json({
      message: "Notification sent successfully",
      data: message,
      recipients: notification.recipients,
      sent: notification.sent
    });
  } catch (error) {
    console.error("ADMIN SEND MESSAGE ERROR:", error);
    res.status(500).json({
      error: error.message || "Failed to send notification"
    });
  }
}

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
      error: "Failed to load messages"
    });
  }
}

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
      error: "Failed to load admin messages"
    });
  }
}

module.exports = {
  sendMessage,
  getMessages,
  getAdminMessages
};
