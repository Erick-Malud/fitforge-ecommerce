const express = require("express");

const { query } = require("../config/database");

const router = express.Router();

// GET /api/health
router.get("/", (req, res) => {
  res.status(200).json({
    success: true,
    status: "OK",
    message: "FitForge backend is running",
    timestamp: new Date().toISOString(),
  });
});

// GET /api/health/database
router.get("/database", async (req, res) => {
  try {
    await query("SELECT 1 AS ok");

    res.status(200).json({
      success: true,
      status: "CONNECTED",
      message: "Database connection is healthy",
      timestamp: new Date().toISOString(),
    });
  } catch (error) {
    console.error(
      "Database health check failed:",
      error.code || "UNKNOWN_ERROR"
    );

    res.status(503).json({
      success: false,
      status: "DISCONNECTED",
      message: "Database service is unavailable",
      timestamp: new Date().toISOString(),
    });
  }
});

module.exports = router;