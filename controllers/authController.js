// Import bcryptjs for hashing passwords and comparing passwords.
const bcrypt = require("bcryptjs");

// Import jsonwebtoken for creating JWT authentication tokens.
const jwt = require("jsonwebtoken");

// Import the database connection pool.
const pool = require("../config/database");


// Get the JWT secret key from environment variables.
// If JWT_SECRET is not available, use the fallback secret key.
const JWT_SECRET =
    process.env.JWT_SECRET || "fallback_default_secret_key";


// ============================================================
// REGISTER NEW USER
// ============================================================

// Create an asynchronous function for registering a new user.
async function register(req, res) {

    // Start try block to handle possible errors.
    try {

        // Get username, email and password from the request body.
        const { username, email, password } = req.body;


        // Check whether username, email or password is missing.
        if (!username || !email || !password) {

            // Send HTTP 400 Bad Request response.
            return res.status(400).json({

                // Send an error message to the frontend.
                error: "Username, email, and password are required"
            });
        }


        // Check whether the password contains at least 6 characters.
        if (password.length < 6) {

            // Send an error response if the password is too short.
            return res.status(400).json({

                // Error message shown to the frontend.
                error: "Password must be at least 6 characters long"
            });
        }


        // ========================================================
        // CHECK WHETHER USERNAME OR EMAIL ALREADY EXISTS
        // ========================================================

        // Execute a database query to find an existing user.
        const userCheck = await pool.query(

            // SQL query to check email or username.
            "SELECT * FROM users WHERE email = $1 OR username = $2",

            // Values used for $1 and $2.
            // trim() removes extra spaces.
            // toLowerCase() makes email comparison case-insensitive.
            [
                email.toLowerCase().trim(),
                username.trim()
            ]
        );


        // Check whether the database returned any existing user.
        if (userCheck.rows.length > 0) {

            // Get the first existing user from the result.
            const existing = userCheck.rows[0];


            // Check whether the email already exists.
            if (
                existing.email.toLowerCase() ===
                email.toLowerCase().trim()
            ) {

                // Send an error saying that the email is already registered.
                return res.status(400).json({
                    error: "Email is already registered"
                });
            }


            // If the email is not the duplicate,
            // the username must already exist.
            return res.status(400).json({
                error: "Username is already taken"
            });
        }


        // ========================================================
        // HASH PASSWORD
        // ========================================================

        // Hash the user's password using bcrypt.
        // The number 10 represents the salt rounds/cost factor.
        const hashedPassword = await bcrypt.hash(password, 10);


        // ========================================================
        // INSERT NEW USER INTO DATABASE
        // ========================================================

        // Insert the new user's information into the users table.
        const newUser = await pool.query(

            // SQL INSERT query to insert new user and return selected columns.
            `INSERT INTO users (username, email, password)
             VALUES ($1, $2, $3)
             RETURNING id, username, email, created_at`,

            // Values supplied to $1, $2 and $3.
            [
                username.trim(),
                email.toLowerCase().trim(),
                hashedPassword
            ]
        );


        // Get the newly created user from the query result.
        const user = newUser.rows[0];


        // ========================================================
        // GENERATE JWT TOKEN
        // ========================================================

        // Create a JWT authentication token.
        const token = jwt.sign(

            // Data stored inside the JWT payload.
            {
                id: user.id,
                username: user.username,
                email: user.email
            },

            // Secret key used to sign the JWT.
            JWT_SECRET,

            // Set the token expiration time to 7 days.
            {
                expiresIn: "7d"
            }
        );


        // ========================================================
        // SEND SUCCESS RESPONSE
        // ========================================================

        // Send HTTP 201 Created response to the frontend.
        res.status(201).json({

            // Success message.
            message: "User registered successfully",

            // Send the generated JWT token.
            token: token,

            // Send basic user information.
            user: {
                id: user.id,
                username: user.username,
                email: user.email
            }
        });


    // Catch any error that occurs during registration.
    } catch (error) {

        // Print the registration error in the Node.js console.
        console.error("REGISTER ERROR:", error);

        // Send HTTP 500 Internal Server Error response.
        res.status(500).json({

            // Send the actual error message if available.
            // Otherwise use the default message.
            error: error.message || "Failed to register user"
        });
    }
}



// ============================================================
// LOGIN USER
// ============================================================

// Create an asynchronous function for user login.
async function login(req, res) {

    // Start try block for error handling.
    try {

        // Get email/username input identifier and password from request body.
        const inputIdentifier = req.body.email || req.body.username || req.body.emailOrUsername;
        const password = req.body.password;


        // Check whether email/username identifier or password is missing.
        if (!inputIdentifier || !password) {

            // Send HTTP 400 Bad Request response.
            return res.status(400).json({

                // Send error message to the frontend.
                error: "Email/Username and password are required"
            });
        }


        // Clean and normalize the entered email or username string.
        const cleanIdentifier = String(inputIdentifier).toLowerCase().trim();


        // ========================================================
        // FIND USER BY EMAIL OR USERNAME
        // ========================================================

        // Search for a user in the database.
        const result = await pool.query(

            // Search using either lowercase email or lowercase username using $1.
            "SELECT * FROM users WHERE LOWER(email) = $1 OR LOWER(username) = $1",

            // Parameter value array supplied to $1.
            [
                cleanIdentifier
            ]
        );


        // Check whether a user was found.
        if (result.rows.length === 0) {

            // Send HTTP 401 Unauthorized response.
            return res.status(401).json({

                // Generic error message for invalid credentials.
                error: "Invalid email/username or password"
            });
        }


        // Get the user record returned by the database.
        const user = result.rows[0];


        // ========================================================
        // COMPARE PASSWORD
        // ========================================================

        // Compare the password entered by the user
        // with the hashed password stored in the database.
        const isPasswordValid = await bcrypt.compare(
            password,
            user.password
        );


        // Check whether the password is incorrect.
        if (!isPasswordValid) {

            // Send HTTP 401 Unauthorized response.
            return res.status(401).json({

                // Send invalid login message.
                error: "Invalid email/username or password"
            });
        }


        // ========================================================
        // GENERATE JWT TOKEN
        // ========================================================

        // Generate a JWT token after successful authentication.
        const token = jwt.sign(

            // Data stored inside the JWT payload.
            {
                id: user.id,
                username: user.username,
                email: user.email
            },

            // Secret key used to sign the JWT.
            JWT_SECRET,

            // Token will expire after 7 days.
            {
                expiresIn: "7d"
            }
        );


        // ========================================================
        // SEND LOGIN SUCCESS RESPONSE
        // ========================================================

        // Send the successful login response to the frontend.
        res.json({

            // Success message.
            message: "Login successful",

            // Send JWT token to the Flutter application.
            token: token,

            // Send logged-in user's information.
            user: {
                id: user.id,
                username: user.username,
                email: user.email
            }
        });


    // Catch errors that occur during login.
    } catch (error) {

        // Print login error in the Node.js console.
        console.error("LOGIN ERROR:", error);

        // Send HTTP 500 Internal Server Error response.
        res.status(500).json({

            // Send error message if available.
            error: error.message || "Failed to log in"
        });
    }
}



// ============================================================
// GET CURRENT USER PROFILE
// ============================================================

// Create a function to get the currently logged-in user's profile.
async function getProfile(req, res) {

    // Start try block for error handling.
    try {

        // Search for the logged-in user using their ID.
        const result = await pool.query(

            // Select user profile information from the database.
            "SELECT id, username, email, created_at FROM users WHERE id = $1",

            // Get the user ID from the authenticated request.
            // req.user is normally created by JWT authentication middleware.
            [
                req.user.id
            ]
        );


        // Check whether the user exists.
        if (result.rows.length === 0) {

            // Send HTTP 404 Not Found response.
            return res.status(404).json({

                // Send user-not-found message.
                error: "User not found"
            });
        }


        // Send the user's profile information to the frontend.
        res.json(result.rows[0]);


    // Catch any profile-related error.
    } catch (error) {

        // Print the profile error in the Node.js console.
        console.error("PROFILE ERROR:", error);

        // Send HTTP 500 Internal Server Error response.
        res.status(500).json({

            // Send error message to the frontend.
            error: "Failed to fetch user profile"
        });
    }
}



// ============================================================
// UPDATE USER FCM TOKEN FOR FIREBASE NOTIFICATIONS
// ============================================================

async function updateFcmToken(req, res) {
    try {
        const { fcmToken } = req.body;
        const userId = req.user.id;

        if (!fcmToken) {
            return res.status(400).json({
                error: "fcmToken is required"
            });
        }

        await pool.query(
            "UPDATE users SET fcm_token = $1 WHERE id = $2",
            [fcmToken, userId]
        );

        res.json({
            message: "FCM token updated successfully",
            fcmToken: fcmToken
        });
    } catch (error) {
        console.error("FCM TOKEN UPDATE ERROR:", error);
        res.status(500).json({
            error: "Failed to update FCM token"
        });
    }
}


// ============================================================
// CLEAR USER FCM TOKEN ON LOGOUT
// ============================================================

// Asynchronous function to clear FCM token when user logs out.
async function clearFcmToken(req, res) {

    // Start try block for error handling.
    try {

        // Extract user ID from authenticated request.
        const userId = req.user.id;


        // Execute SQL query setting fcm_token to NULL in users table.
        await pool.query(

            // SQL UPDATE statement.
            "UPDATE users SET fcm_token = NULL WHERE id = $1",

            // Parameter value for $1.
            [userId]
        );


        // Return success message JSON response.
        res.json({

            // Success message.
            message: "FCM token cleared successfully on logout"
        });


    // Catch any error during FCM token removal.
    } catch (error) {

        // Log error in console.
        console.error("CLEAR FCM TOKEN ERROR:", error);


        // Send HTTP 500 error response.
        res.status(500).json({

            // Error message.
            error: "Failed to clear FCM token"
        });
    }
}


// ============================================================
// EXPORT FUNCTIONS
// ============================================================

// Export the functions so they can be used in the routes file.
module.exports = {

    // Export the registration function.
    register,

    // Export the login function.
    login,

    // Export the profile function.
    getProfile,

    // Export FCM token update function.
    updateFcmToken,

    // Export FCM token clear function.
    clearFcmToken
};