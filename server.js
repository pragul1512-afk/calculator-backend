require("dotenv").config();
const express = require("express");
const cors = require("cors");
const path = require("path");

const stripeController = require("./controllers/stripeController");
const stripeRoutes = require("./routes/stripeRoutes");
const authRoutes = require("./routes/authRoutes");
const calculatorRoutes = require("./routes/calculatorRoutes");
const messageRoutes = require("./routes/messageRoutes");

const app = express();
app.use(cors());

app.post("/api/stripe/webhook", express.raw({ type: "application/json" }), stripeController.stripeWebhook);

app.use(express.json());

app.get("/health", (req, res) => {
  res.json({ status: "ok", message: "Calculator backend is running", port: Number(process.env.PORT || 3000) });
});

app.use("/api/auth", authRoutes);
app.use("/api", calculatorRoutes);
app.use("/api", messageRoutes);
app.use("/api/stripe", stripeRoutes);

const PUBLIC_DIR = path.join(__dirname, "public", "web");
app.use(express.static(PUBLIC_DIR));

app.use((req, res, next) => {
  if (req.method === "GET" && !req.path.startsWith("/api")) {
    return res.sendFile(path.join(PUBLIC_DIR, "index.html"), (error) => { if (error) next(); });
  }
  next();
});

app.use("/api", (req, res) => {
  res.status(404).json({ error: "API endpoint not found", method: req.method, path: req.originalUrl });
});

app.use((req, res) => {
  res.status(404).json({ error: "Route not found", method: req.method, path: req.originalUrl });
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, "0.0.0.0", () => {
  console.log("Calculator server running on port " + PORT);
  console.log("Health check: http://localhost:" + PORT + "/health");
});
