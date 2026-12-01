require("dotenv").config();
const express = require("express");
const cors = require("cors");
const path = require("path");

const authRoutes = require("./routes/authRoutes");
const calculatorRoutes = require("./routes/calculatorRoutes");

const app = express();

app.use(cors());
app.use(express.json());

// Health check - useful for testing the backend from a phone/browser.
app.get("/health", (req, res) => {
  res.json({
    status: "ok",
    message: "Calculator backend is running",
    port: Number(process.env.PORT || 3000)
  });
});

// API routes
app.use("/api/auth", authRoutes);
app.use("/api", calculatorRoutes);

// Flutter Web frontend static files
const PUBLIC_DIR = path.join(__dirname, "public", "web");
app.use(express.static(PUBLIC_DIR));

// Serve Flutter UI index.html for non-API GET requests
app.use((req, res, next) => {
  if (req.method === "GET" && !req.path.startsWith("/api")) {
    return res.sendFile(path.join(PUBLIC_DIR, "index.html"), (error) => {
      if (error) {
        next();
      }
    });
  }
  next();
});

// Always return JSON for unknown API routes.
// This prevents Flutter from receiving plain-text "Not Found"
// and then failing while trying to jsonDecode() the response.
app.use("/api", (req, res) => {
  res.status(404).json({
    error: "API endpoint not found",
    method: req.method,
    path: req.originalUrl
  });
});

// Final fallback for non-API requests.
app.use((req, res) => {
  res.status(404).json({
    error: "Route not found",
    method: req.method,
    path: req.originalUrl
  });
});

const PORT = process.env.PORT || 3000;

// Listen on all network interfaces so a physical Android phone
// on the same Wi-Fi can reach this Node.js server.
app.listen(PORT, "0.0.0.0", () => {
  console.log(`Calculator server running on port ${PORT}`);
  console.log(`Health check: http://localhost:${PORT}/health`);
});
