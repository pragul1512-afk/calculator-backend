const express = require("express");
const router = express.Router();

const messageController = require("../controllers/messageController");
const authenticateToken = require("../middleware/authMiddleware");
const requireAdmin = require("../middleware/adminMiddleware");

// Normal logged-in users can view messages
router.get(
  "/messages",
  authenticateToken,
  messageController.getMessages
);

// Only admin can send messages
router.post(
  "/admin/messages",
  authenticateToken,
  requireAdmin,
  messageController.sendAdminMessage || messageController.sendMessage
);

// Only admin can view sent-message history
router.get(
  "/admin/messages",
  authenticateToken,
  requireAdmin,
  messageController.getAdminMessages
);

module.exports = router;
