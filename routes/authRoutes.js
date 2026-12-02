const express = require("express");
const router = express.Router();
const authController = require("../controllers/authController");
const authenticateToken = require("../middleware/authMiddleware");

// Register route
router.post("/register", authController.register);

// Login route
router.post("/login", authController.login);

// Current user profile route
router.get("/me", authenticateToken, authController.getProfile);

// Update FCM Token route for Firebase messaging
router.post("/fcm-token", authenticateToken, authController.updateFcmToken);

// Clear FCM Token route on logout to stop notification exchange
router.post("/clear-fcm-token", authenticateToken, authController.clearFcmToken);

module.exports = router;
