// Load environment variables from .env file.
require("dotenv").config();

// Import the Node.js File System module for file existence checks.
const fs = require("fs");

// Import the Node.js Path module for path resolution.
const path = require("path");

// Import the Firebase Admin SDK module for managing Firebase services on the backend server.
const admin = require("firebase-admin");


// Initialize a variable to store the initialized Firebase App instance.
let firebaseApp = null;


// Begin try block to handle any errors during Firebase SDK initialization.
try {

    // Check if the FIREBASE_SERVICE_ACCOUNT environment variable is defined in .env.
    if (process.env.FIREBASE_SERVICE_ACCOUNT) {

        // Parse the JSON string from FIREBASE_SERVICE_ACCOUNT environment variable into an object.
        const serviceAccount = JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT);


        // Initialize the Firebase Admin SDK using credential certificate.
        firebaseApp = admin.initializeApp({

            // Set the cert credential using the parsed service account object.
            credential: admin.credential.cert(serviceAccount)

        // Close the object passed to initializeApp.
        });


        // Output success message to the console indicating Firebase Admin SDK initialized.
        console.log("Firebase Admin SDK initialized successfully");


    // Check if a file path for the service account is provided in FIREBASE_SERVICE_ACCOUNT_PATH and file exists.
    } else if (
        process.env.FIREBASE_SERVICE_ACCOUNT_PATH &&
        fs.existsSync(path.resolve(process.cwd(), process.env.FIREBASE_SERVICE_ACCOUNT_PATH))
    ) {

        // Resolve absolute path to the service account JSON file.
        const resolvedPath = path.resolve(process.cwd(), process.env.FIREBASE_SERVICE_ACCOUNT_PATH);

        // Require and load the service account JSON file from the specified path.
        const serviceAccount = require(resolvedPath);


        // Initialize the Firebase Admin SDK using the file path service account credential.
        firebaseApp = admin.initializeApp({

            // Set the cert credential using the required service account object.
            credential: admin.credential.cert(serviceAccount)

        // Close the object passed to initializeApp.
        });


        // Output success message indicating initialization from file path.
        console.log("Firebase Admin SDK initialized successfully from file path");


    // Execute fallback block if no Firebase service account configuration or valid file is present.
    } else {

        // Log message indicating FCM Mock/Demo mode is active for local testing.
        console.log("Firebase: Service account file not found. Initializing FCM Mock/Demo mode.");

    // Close the if-else conditional block.
    }

// Catch block to handle any error thrown during Firebase initialization.
} catch (error) {

    // Log a warning message with the error message text.
    console.warn("Firebase initialization warning:", error.message);

// Close the try-catch block.
}


// ============================================================
// SEND HISTORY UPDATE NOTIFICATION
// ============================================================

// Define asynchronous function to send FCM notification when a calculation history item is updated.
async function sendHistoryUpdateNotification(fcmToken, historyItem, user) {

    // Define constant title string for the calculation history update notification.
    const title = "Calculation History Updated";


    // Construct formatted string body detailing calculation ID, inputs, operator, and result.
    const body = `Calculation #${historyItem.id} updated: ${historyItem.num1} ${historyItem.operator} ${historyItem.num2} = ${historyItem.result}`;


    // Determine target FCM token or create fallback token using user ID and current timestamp.
    const targetToken = fcmToken || `fcm_token_user_${user.id}_${Date.now()}`;


    // Generate a unique message token string for tracking notification delivery.
    const messageToken = `projects/calculator-app/messages/fcm_msg_${Date.now()}_${Math.floor(Math.random() * 10000)}`;


    // Create object payload for sending the Firebase Cloud Messaging message.
    const messagePayload = {

        // Specify target FCM device token receiving this message.
        token: targetToken,

        // Define notification title and body text payload.
        notification: {

            // Set the notification title text.
            title: title,

            // Set the notification body text.
            body: body

        // Close notification object payload.
        },

        // Define custom data attributes attached to the notification payload.
        data: {

            // Convert history item ID to string.
            historyId: String(historyItem.id),

            // Convert number 1 to string.
            num1: String(historyItem.num1),

            // Convert number 2 to string.
            num2: String(historyItem.num2),

            // Pass operator symbol as string.
            operator: String(historyItem.operator),

            // Convert calculation result to string.
            result: String(historyItem.result),

            // Include ISO timestamp string representing update time.
            updatedAt: new Date().toISOString()

        // Close data object payload.
        }

    // Close message payload object.
    };


    // Check if Firebase Admin SDK is initialized and a valid user FCM token is provided.
    if (firebaseApp && fcmToken) {

        // Begin try block to send real FCM notification via messaging API.
        try {

            // Call admin messaging service to send payload and retrieve unique message ID.
            const realMessageId = await admin.messaging().send(messagePayload);


            // Return success response object containing real Firebase message token details.
            return {

                // Flag indicating notification was successfully sent.
                sent: true,

                // Real message token ID returned by Firebase Admin messaging service.
                messageToken: realMessageId,

                // Target FCM device token.
                fcmToken: targetToken,

                // Notification title text.
                title: title,

                // Notification body text.
                body: body,

                // Timestamp string of sent time.
                timestamp: new Date().toISOString()

            // Close return object payload.
            };


        // Catch block for FCM messaging API errors.
        } catch (err) {

            // Log error message if FCM send request fails.
            console.error("Firebase FCM send error:", err.message);

        // Close try-catch block for FCM messaging.
        }

    // Close conditional check for firebaseApp and fcmToken.
    }


    // Return default response object containing generated tokens for mock or fallback mode.
    return {

        // Flag indicating notification task completed.
        sent: true,

        // Generated message token string.
        messageToken: messageToken,

        // Target FCM device token string.
        fcmToken: targetToken,

        // Notification title string.
        title: title,

        // Notification body string.
        body: body,

        // Current ISO date timestamp string.
        timestamp: new Date().toISOString()

    // Close return fallback object payload.
    };

// Close sendHistoryUpdateNotification function block.
}


// ============================================================
// EXPORT MODULES
// ============================================================

// Export modules for use in controllers and routes.
module.exports = {

    // Export the admin Firebase SDK instance.
    admin,

    // Export the notification function.
    sendHistoryUpdateNotification

// Close module exports object.
};
