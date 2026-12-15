const express = require("express");
const router = express.Router();

const stripeController = require("../controllers/stripeController");
const authenticateToken = require("../middleware/authMiddleware");

router.post(
  "/create-checkout",
  authenticateToken,
  stripeController.createCheckoutSession
);

module.exports = router;