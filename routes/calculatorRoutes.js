// Import the Express framework.
const express = require("express");

// Create a new Express Router object.
// This router will contain all calculator-related API routes.
const router = express.Router();

// Import the calculator controller.
// The controller contains the actual logic for calculation and history operations.
const calculatorController = require("../controllers/calculatorController");

// Import the JWT authentication middleware.
// This middleware checks whether the user has a valid authentication token.
const authenticateToken = require("../middleware/authMiddleware");

// All calculator endpoints are protected with JWT authentication.

// POST request for performing a calculation.
// authenticateToken checks the user's JWT before calling calculate().
router.post(
    "/calculate",
    authenticateToken,
    calculatorController.calculate
);

// GET request for retrieving the logged-in user's calculation history.
// Authentication is required before accessing the history.
router.get(
    "/history",
    authenticateToken,
    calculatorController.getHistory
);

// PUT request for updating an existing history record.
// :id represents the ID of the history record to be updated.
router.put(
    "/history/:id",
    authenticateToken,
    calculatorController.updateHistory
);

// DELETE request for deleting an existing history record.
// :id represents the ID of the history record to be deleted.
router.delete(
    "/history/:id",
    authenticateToken,
    calculatorController.deleteHistory
);

// Export this router so it can be imported and used in the main server file.
module.exports = router;