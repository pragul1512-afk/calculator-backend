// Import the calculator model containing mathematical operations.
const calculatorModel = require("../models/calculatorModel");

// Import the PostgreSQL database connection pool.
const pool = require("../config/database");

// Import the Firebase notification service function.
const { sendHistoryUpdateNotification } = require("../config/firebase");


// Convert PostgreSQL NUMERIC values to JavaScript numbers for Flutter.
function normalizeCalculation(row) {
    if (!row) return row;
    return {
        ...row,
        id: row.id !== null && row.id !== undefined ? Number(row.id) : row.id,
        user_id: row.user_id !== null && row.user_id !== undefined ? Number(row.user_id) : row.user_id,
        num1: row.num1 !== null && row.num1 !== undefined ? Number(row.num1) : row.num1,
        num2: row.num2 !== null && row.num2 !== undefined ? Number(row.num2) : row.num2,
        result: row.result !== null && row.result !== undefined ? Number(row.result) : row.result
    };
}


// ============================================================
// CALCULATE AND SAVE CALCULATION
// ============================================================

// Asynchronous function to calculate result and save record for authenticated user.
async function calculate(req, res) {

    // Start try block for error handling.
    try {

        // Extract num1, num2, and operator from request body.
        const { num1, num2, operator } = req.body;


        // Extract user ID from authenticated JWT request.
        const userId = req.user.id;


        // Check whether num1, num2, or operator is missing.
        if (num1 === undefined || num2 === undefined || !operator) {

            // Send HTTP 400 Bad Request response.
            return res.status(400).json({

                // Send error message to frontend.
                error: "Two numbers and an operator are required"
            });
        }


        // Convert num1 to numeric type double/float.
        const number1 = Number(num1);


        // Convert num2 to numeric type double/float.
        const number2 = Number(num2);


        // Check whether numbers are valid finite numbers.
        if (!Number.isFinite(number1) || !Number.isFinite(number2)) {
            return res.status(400).json({
                error: "Numbers must be valid numeric values"
            });
        }


        // Perform calculation using calculatorModel.
        const result = calculatorModel.calculate(number1, number2, operator);


        // Query database to retrieve user's saved FCM device token.
        const userQuery = await pool.query(

            // SQL query to fetch fcm_token from users table.
            "SELECT fcm_token FROM users WHERE id = $1",

            // Parameter value for $1.
            [userId]
        );


        // Get user FCM token or fallback to null.
        const fcmToken = userQuery.rows[0]?.fcm_token || null;


        // Insert calculation history record into PostgreSQL database.
        const saved = await pool.query(

            // SQL INSERT query storing calculation details and FCM token in DB.
            `INSERT INTO calculation_history (user_id, num1, num2, operator, result, fcm_token)
             VALUES ($1, $2, $3, $4, $5, $6)
             RETURNING *`,

            // Parameter values for $1 through $6.
            [userId, number1, number2, operator, result, fcmToken]
        );


        // Return newly saved calculation record as normalized JSON.
        res.json(normalizeCalculation(saved.rows[0]));


    // Catch any calculation error.
    } catch (error) {

        // Log calculation error in Node.js console.
        console.error("CALCULATE ERROR:", error);


        // Send HTTP 400 Bad Request error response.
        res.status(400).json({

            // Send error message.
            error: error.message || "Unknown backend error"
        });
    }
}


// ============================================================
// GET USER CALCULATION HISTORY
// ============================================================

// Asynchronous function to fetch history for logged-in user.
async function getHistory(req, res) {

    // Start try block for error handling.
    try {

        // Extract user ID from JWT token.
        const userId = req.user.id;


        // Query database for user's calculation history ordered by creation time.
        const result = await pool.query(

            // SQL SELECT query filtering by user_id.
            `SELECT * FROM calculation_history
             WHERE user_id = $1
             ORDER BY created_at DESC`,

            // Parameter value for $1.
            [userId]
        );


        // Send list of history records as normalized JSON.
        res.json(result.rows.map(normalizeCalculation));


    // Catch any history retrieval error.
    } catch (error) {

        // Log history error in console.
        console.error("GET HISTORY ERROR:", error);


        // Send HTTP 400 Bad Request error.
        res.status(400).json({

            // Send error message.
            error: error.message || "Unknown backend error"
        });
    }
}


// ============================================================
// UPDATE CALCULATION HISTORY RECORD
// ============================================================

// Asynchronous function to update an existing calculation history record.
async function updateHistory(req, res) {

    // Start try block for error handling.
    try {

        // Extract history ID from request params.
        const { id } = req.params;


        // Extract updated values from request body.
        const { num1, num2, operator } = req.body;


        // Extract user ID from authenticated token.
        const userId = req.user.id;


        // Convert num1 to Number.
        const number1 = Number(num1);


        // Convert num2 to Number.
        const number2 = Number(num2);


        // Check valid numbers.
        if (!Number.isFinite(number1) || !Number.isFinite(number2)) {
            return res.status(400).json({
                error: "Numbers must be valid numeric values"
            });
        }


        // Calculate new result using calculatorModel.
        const result = calculatorModel.calculate(number1, number2, operator);


        // Execute SQL UPDATE query on calculation_history table.
        const updated = await pool.query(

            // SQL UPDATE statement.
            `UPDATE calculation_history
             SET num1 = $1, num2 = $2, operator = $3, result = $4
             WHERE id = $5 AND user_id = $6
             RETURNING *`,

            // Parameter values for $1 through $6.
            [number1, number2, operator, result, id, userId]
        );


        // Check whether any row was updated.
        if (updated.rows.length === 0) {

            // Send HTTP 404 Not Found error.
            return res.status(404).json({

                // Error message shown to client.
                error: "History record not found or unauthorized"
            });
        }


        // Get the updated history record from database result.
        const updatedRecord = updated.rows[0];


        // Query database to fetch user details & FCM token.
        const userQuery = await pool.query(

            // SQL query to retrieve user fcm_token.
            "SELECT id, username, email, fcm_token FROM users WHERE id = $1",

            // Parameter value for $1.
            [userId]
        );


        // Get user object or default fallback.
        const user = userQuery.rows[0] || { id: userId, username: "User" };


        // Send Firebase Cloud Messaging notification.
        const notificationResult = await sendHistoryUpdateNotification(
            user.fcm_token,
            updatedRecord,
            user
        );


        // Extract FCM token to store in database.
        const fcmTokenToStore = notificationResult.fcmToken || user.fcm_token || null;


        // Extract Firebase message token to store in database.
        const messageTokenToStore = notificationResult.messageToken || null;


        // Update database table calculation_history with FCM token and Firebase message token.
        await pool.query(

            // SQL UPDATE statement for storing tokens in DB.
            `UPDATE calculation_history
             SET fcm_token = $1, message_token = $2
             WHERE id = $3 AND user_id = $4`,

            // Parameter values for $1 through $4.
            [fcmTokenToStore, messageTokenToStore, id, userId]
        );


        // Attach stored FCM token to record object.
        updatedRecord.fcm_token = fcmTokenToStore;


        // Attach stored message token to record object.
        updatedRecord.message_token = messageTokenToStore;


        // Return updated history record JSON response to client.
        res.json(normalizeCalculation(updatedRecord));


    // Catch any update error.
    } catch (error) {

        // Log update error in console.
        console.error("UPDATE HISTORY ERROR:", error);


        // Send HTTP 400 Bad Request error response.
        res.status(400).json({

            // Send error message.
            error: error.message || "Unknown backend error"
        });
    }
}


// ============================================================
// DELETE CALCULATION HISTORY RECORD
// ============================================================

// Asynchronous function to delete a history record.
async function deleteHistory(req, res) {

    // Start try block for error handling.
    try {

        // Extract history record ID from request params.
        const { id } = req.params;


        // Extract user ID from authenticated token.
        const userId = req.user.id;


        // Execute SQL DELETE query on calculation_history table.
        const deleted = await pool.query(

            // SQL DELETE query matching record ID and user_id.
            `DELETE FROM calculation_history
             WHERE id = $1 AND user_id = $2
             RETURNING *`,

            // Parameter values for $1 and $2.
            [id, userId]
        );


        // Check whether any row was deleted.
        if (deleted.rows.length === 0) {

            // Send HTTP 404 Not Found error.
            return res.status(404).json({

                // Error message shown to client.
                error: "History record not found or unauthorized"
            });
        }


        // Send deletion success message and deleted record data.
        res.json({

            // Success message.
            message: "History deleted successfully",

            // Deleted record object.
            data: normalizeCalculation(deleted.rows[0])
        });


    // Catch any deletion error.
    } catch (error) {

        // Log deletion error in console.
        console.error("DELETE HISTORY ERROR:", error);


        // Send HTTP 400 Bad Request error response.
        res.status(400).json({

            // Send error message.
            error: error.message || "Unknown backend error"
        });
    }
}


// ============================================================
// EXPORT FUNCTIONS
// ============================================================

// Export controller functions for routes.
module.exports = {

    // Calculate endpoint handler.
    calculate,

    // Get history endpoint handler.
    getHistory,

    // Update history endpoint handler.
    updateHistory,

    // Delete history endpoint handler.
    deleteHistory
};
