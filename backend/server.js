
const express = require("express");
const cors = require("cors");
require("dotenv").config();

const app = express();

const PORT = process.env.PORT || 5000;

// Middleware
app.use(
  cors({
    origin: [
      "http://localhost:5173",
      "http://localhost:8081",
    ],
  })
);

app.use(express.json());

// Root route
app.get("/", (req, res) => {
  res.json({
    success: true,
    message: "Welcome to FitForge API",
    version: "1.0.0",
  });
});

// Health check route
app.get("/api/health", (req, res) => {
  res.status(200).json({
    success: true,
    status: "OK",
    message: "FitForge backend is running",
    timestamp: new Date().toISOString(),
  });
});

// Start server
app.listen(PORT, "127.0.0.1", () => {
  console.log("--------------------------------");
  console.log("FitForge Backend Server");
  console.log(`Server running on port ${PORT}`);
  console.log(`API: http://localhost:${PORT}`);
  console.log("--------------------------------");
});