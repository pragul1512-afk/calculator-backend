require("dotenv").config();
const { Pool } = require("pg");
const bcrypt = require("bcryptjs");

const connectionString =
  process.env.DATABASE_URL ||
  `postgresql://${process.env.DB_USER || "postgres"}:${encodeURIComponent(process.env.DB_PASSWORD || "ragul")}@${process.env.DB_HOST || "localhost"}:${process.env.DB_PORT || 5432}/${process.env.DB_NAME || "calculator_db"}`;

const maskedUrl = connectionString.replace(/:([^:@]+)@/, ":****@");
console.log(`Connecting to PostgreSQL via URL: ${maskedUrl}`);

const useSsl =
  connectionString.includes("neon.tech") ||
  connectionString.includes("sslmode=require") ||
  process.env.NODE_ENV === "production";

const pool = new Pool({
  connectionString,
  ssl: useSsl ? { rejectUnauthorized: false } : false
});

async function initDb() {
  try {
    await pool.query(`
      CREATE TABLE IF NOT EXISTS users (
        id SERIAL PRIMARY KEY,
        username VARCHAR(100) UNIQUE NOT NULL,
        email VARCHAR(150) UNIQUE NOT NULL,
        password VARCHAR(255) NOT NULL,
        role VARCHAR(20) NOT NULL DEFAULT 'user',
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      );
    `);

    await pool.query(`
      ALTER TABLE users ADD COLUMN IF NOT EXISTS role VARCHAR(20) NOT NULL DEFAULT 'user';
    `);

    await pool.query(`
      ALTER TABLE users ADD COLUMN IF NOT EXISTS plan VARCHAR(30) NOT NULL DEFAULT 'free';
    `);

    await pool.query(`
      ALTER TABLE users ADD COLUMN IF NOT EXISTS stripe_customer_id VARCHAR(255);
    `);

    await pool.query(`
      ALTER TABLE users ADD COLUMN IF NOT EXISTS stripe_subscription_id VARCHAR(255);
    `);

    await pool.query(`
      ALTER TABLE users ADD COLUMN IF NOT EXISTS subscription_status VARCHAR(50) DEFAULT 'inactive';
    `);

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

    await pool.query(`
      ALTER TABLE calculation_history
      ADD COLUMN IF NOT EXISTS user_id INTEGER REFERENCES users(id) ON DELETE CASCADE;
    `);

    await pool.query(`
      ALTER TABLE users ADD COLUMN IF NOT EXISTS fcm_token VARCHAR(255);
    `);

    await pool.query(`
      ALTER TABLE calculation_history
      ADD COLUMN IF NOT EXISTS fcm_token VARCHAR(255),
      ADD COLUMN IF NOT EXISTS message_token VARCHAR(500);
    `);

    await pool.query(`
      CREATE TABLE IF NOT EXISTS admin_messages (
        id SERIAL PRIMARY KEY,
        title VARCHAR(200) NOT NULL,
        body TEXT NOT NULL,
        created_by INTEGER REFERENCES users(id) ON DELETE SET NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      );
    `);

    if (process.env.ADMIN_EMAIL && process.env.ADMIN_PASSWORD) {
      const email = process.env.ADMIN_EMAIL.toLowerCase().trim();
      const username = process.env.ADMIN_USERNAME || "admin";
      const hash = await bcrypt.hash(process.env.ADMIN_PASSWORD, 10);

      await pool.query(
        `INSERT INTO users (username, email, password, role)
         VALUES ($1, $2, $3, 'admin')
         ON CONFLICT (email)
         DO UPDATE SET role = 'admin'`,
        [username, email, hash]
      );

      console.log(`Admin account ready: ${email}`);
    }

    console.log("PostgreSQL tables initialized successfully");
  } catch (err) {
    console.error("Failed to initialize PostgreSQL tables:", err);
  }
}

pool.on("connect", () => console.log("PostgreSQL connected successfully"));
pool.on("error", (error) => console.error("PostgreSQL Pool Error:", error));
initDb();

module.exports = pool;
