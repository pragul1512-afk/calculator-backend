// Load environment variables from .env file into process.env.
require("dotenv").config();

// Import the Pool class from pg module.
const { Pool } = require("pg");


// ============================================================
// DATABASE CONNECTION CONFIGURATION
// ============================================================

// Get database URL from environment variable or construct fallback.
const connectionString =
    process.env.DATABASE_URL ||
    `postgresql://${process.env.DB_USER || "postgres"}:${encodeURIComponent(process.env.DB_PASSWORD || "ragul")}@${process.env.DB_HOST || "localhost"}:${process.env.DB_PORT || 5432}/${process.env.DB_NAME || "calculator_db"}`;


// Mask password before logging connection URL in console.
const maskedUrl = connectionString.replace(/:([^:@]+)@/, ":****@");


// Log database connection attempt URL.
console.log(`Connecting to PostgreSQL via URL: ${maskedUrl}`);


// Determine whether SSL is required for database connection (e.g. Neon PostgreSQL or cloud production).
const useSsl =
    connectionString.includes("neon.tech") ||
    connectionString.includes("sslmode=require") ||
    process.env.NODE_ENV === "production";


// Create PostgreSQL connection pool using pg.Pool with SSL support for Neon.
const pool = new Pool({

    // Set connection string.
    connectionString: connectionString,

    // Configure SSL for Neon cloud database.
    ssl: useSsl ? { rejectUnauthorized: false } : false
});


// ============================================================
// INITIALIZE DATABASE TABLES
// ============================================================

// Asynchronous function to initialize required database tables automatically.
async function initDb() {

    // Start try block for table creation error handling.
    try {

        // Execute SQL query to create users table if it does not exist.
        await pool.query(`
            CREATE TABLE IF NOT EXISTS users (
                id SERIAL PRIMARY KEY,
                username VARCHAR(100) UNIQUE NOT NULL,
                email VARCHAR(150) UNIQUE NOT NULL,
                password VARCHAR(255) NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            );
        `);


        // Execute SQL query to create calculation_history table if it does not exist.
        await pool.query(`
            CREATE TABLE IF NOT EXISTS calculation_history (
                id SERIAL PRIMARY KEY,
                user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
                num1 NUMERIC NOT NULL,
                num2 NUMERIC NOT NULL,
                operator VARCHAR(10) NOT NULL,
                result NUMERIC NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            );
        `);


        // Ensure user_id column exists in calculation_history table.
        await pool.query(`
            ALTER TABLE calculation_history
            ADD COLUMN IF NOT EXISTS user_id INTEGER REFERENCES users(id) ON DELETE CASCADE;
        `);


        // Ensure fcm_token column exists in users table for Firebase Cloud Messaging.
        await pool.query(`
            ALTER TABLE users
            ADD COLUMN IF NOT EXISTS fcm_token VARCHAR(255);
        `);


        // Ensure fcm_token and message_token columns exist in calculation_history table.
        await pool.query(`
            ALTER TABLE calculation_history
            ADD COLUMN IF NOT EXISTS fcm_token VARCHAR(255),
            ADD COLUMN IF NOT EXISTS message_token VARCHAR(500);
        `);


        // Log table initialization success message.
        console.log("PostgreSQL tables initialized successfully");


    // Catch any error during table initialization.
    } catch (err) {

        // Log table initialization error.
        console.error("Failed to initialize PostgreSQL tables:", err);
    }
}


// Event listener for new database connections.
pool.on("connect", () => {

    // Log successful connection.
    console.log("PostgreSQL connected successfully");
});


// Event listener for pool errors.
pool.on("error", (error) => {

    // Log pool error.
    console.error("PostgreSQL Pool Error:", error);
});


// Execute table initialization function.
initDb();


// Export database pool instance.
module.exports = pool;
