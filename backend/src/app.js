const express = require("express");
const cors = require("cors");

const healthRoutes = require("./routes/health.routes");
const authRoutes = require("./routes/auth.routes");

const {
  notFound,
  errorHandler,
} = require("./middleware/error.middleware");

const app = express();

// Application configuration
app.disable("x-powered-by");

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
  res.status(200).json({
    success: true,
    message: "Welcome to FitForge API",
    version: "1.0.0",
  });
});

// API routes
app.use("/api/health", healthRoutes);
app.use("/api/auth", authRoutes);

// Error handling middleware
app.use(notFound);
app.use(errorHandler);

module.exports = app;