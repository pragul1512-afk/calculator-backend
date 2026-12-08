const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
const pool = require("../config/database");

const JWT_SECRET =
  process.env.JWT_SECRET || "fallback_default_secret_key";

// ============================================================
// REGISTER NEW USER
// ============================================================

async function register(req, res) {
  try {
    const { username, email, password } = req.body;

    if (!username || !email || !password) {
      return res.status(400).json({ error: "Username, email, and password are required" });
    }

    if (password.length < 6) {
      return res.status(400).json({ error: "Password must be at least 6 characters long" });
    }

    const userCheck = await pool.query(
      "SELECT * FROM users WHERE email = $1 OR username = $2",
      [email.toLowerCase().trim(), username.trim()]
    );

    if (userCheck.rows.length > 0) {
      const existing = userCheck.rows[0];
      if (existing.email.toLowerCase() === email.toLowerCase().trim()) {
        return res.status(400).json({ error: "Email is already registered" });
      }
      return res.status(400).json({ error: "Username is already taken" });
    }

    const hashedPassword = await bcrypt.hash(password, 10);

    const newUser = await pool.query(
      "INSERT INTO users (username, email, password, role) VALUES ($1, $2, $3, 'user') RETURNING id, username, email, role, created_at",
      [username.trim(), email.toLowerCase().trim(), hashedPassword]
    );

    const user = newUser.rows[0];
    const token = jwt.sign(
      { id: user.id, username: user.username, email: user.email, role: user.role || "user" },
      JWT_SECRET,
      { expiresIn: "7d" }
    );

    res.status(201).json({
      message: "User registered successfully",
      token,
      user: {
        id: user.id,
        username: user.username,
        email: user.email,
        role: user.role || "user",
        created_at: user.created_at
      }
    });
  } catch (error) {
    console.error("REGISTER ERROR:", error);
    res.status(500).json({ error: error.message || "Failed to register user" });
  }
}

// ============================================================
// LOGIN USER
// ============================================================

async function login(req, res) {
  try {
    const inputIdentifier =
      req.body.email || req.body.username || req.body.emailOrUsername;
    const password = req.body.password;

    if (!inputIdentifier || !password) {
      return res.status(400).json({ error: "Email/Username and password are required" });
    }

    const cleanIdentifier = String(inputIdentifier).toLowerCase().trim();
    const result = await pool.query(
      "SELECT * FROM users WHERE LOWER(email) = $1 OR LOWER(username) = $1",
      [cleanIdentifier]
    );

    if (result.rows.length === 0) {
      return res.status(401).json({ error: "Invalid email/username or password" });
    }

    const user = result.rows[0];
    const isPasswordValid = await bcrypt.compare(password, user.password);

    if (!isPasswordValid) {
      return res.status(401).json({ error: "Invalid email/username or password" });
    }

    const role = user.role || "user";
    const token = jwt.sign(
      { id: user.id, username: user.username, email: user.email, role },
      JWT_SECRET,
      { expiresIn: "7d" }
    );

    res.json({
      message: "Login successful",
      token,
      user: {
        id: user.id,
        username: user.username,
        email: user.email,
        role,
        created_at: user.created_at
      }
    });
  } catch (error) {
    console.error("LOGIN ERROR:", error);
    res.status(500).json({ error: error.message || "Failed to log in" });
  }
}

// ============================================================
// GET CURRENT USER PROFILE
// ============================================================

async function getProfile(req, res) {
  try {
    const result = await pool.query(
      "SELECT id, username, email, role, created_at FROM users WHERE id = $1",
      [req.user.id]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: "User not found" });
    }

    res.json(result.rows[0]);
  } catch (error) {
    console.error("PROFILE ERROR:", error);
    res.status(500).json({ error: "Failed to fetch user profile" });
  }
}

// ============================================================
// UPDATE USER FCM TOKEN FOR FIREBASE NOTIFICATIONS
// ============================================================

async function updateFcmToken(req, res) {
  try {
    const { fcmToken } = req.body;
    if (!fcmToken) {
      return res.status(400).json({ error: "fcmToken is required" });
    }

    await pool.query("UPDATE users SET fcm_token = $1 WHERE id = $2", [fcmToken, req.user.id]);

    res.json({ message: "FCM token updated successfully", fcmToken });
  } catch (error) {
    console.error("FCM TOKEN UPDATE ERROR:", error);
    res.status(500).json({ error: "Failed to update FCM token" });
  }
}

// ============================================================
// CLEAR USER FCM TOKEN ON LOGOUT
// ============================================================

async function clearFcmToken(req, res) {
  try {
    await pool.query("UPDATE users SET fcm_token = NULL WHERE id = $1", [req.user.id]);

    res.json({ message: "FCM token cleared successfully on logout" });
  } catch (error) {
    console.error("CLEAR FCM TOKEN ERROR:", error);
    res.status(500).json({ error: "Failed to clear FCM token" });
  }
}

module.exports = {
  register,
  login,
  getProfile,
  updateFcmToken,
  clearFcmToken
};
