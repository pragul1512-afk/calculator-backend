const express = require("express");
const router = express.Router();

const messageController = require("../controllers/messageController");
const authenticateToken = require("../middleware/authMiddleware");
const requireAdmin = require("../middleware/adminMiddleware");

// Every authenticated user can view messages.
router.get(
  "/messages",
  authenticateToken,
  messageController.getMessages
);

// Only an authenticated admin can send a notification.
router.post(
  "/admin/messages",
  authenticateToken,
  requireAdmin,
  messageController.sendMessage
);

// Only an authenticated admin can view the admin message history.
router.get(
  "/admin/messages",
  authenticateToken,
  requireAdmin,
  messageController.getAdminMessages
);

module.exports = router;
