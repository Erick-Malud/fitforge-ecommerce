const express = require("express");
const { rateLimit } = require("express-rate-limit");

const {
  register,
  login,
  getMe,
  getAdminCheck,
} = require("../controllers/auth.controller");

const {
  requireAuth,
} = require("../middleware/auth.middleware");

const {
  requireRoles,
} = require("../middleware/role.middleware");

const router = express.Router();

// Prevent caching authentication responses
router.use((req, res, next) => {
  res.setHeader("Cache-Control", "no-store");
  next();
});

// Registration rate limiter
const registrationLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 8,
  standardHeaders: "draft-7",
  legacyHeaders: false,

  message: {
    success: false,
    message:
      "Too many registration attempts. Please try again later.",
  },
});

// Login rate limiter
const loginLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 10,
  standardHeaders: "draft-7",
  legacyHeaders: false,

  message: {
    success: false,
    message:
      "Too many login attempts. Please try again later.",
  },
});

// Public routes
router.post(
  "/register",
  registrationLimiter,
  register
);

router.post(
  "/login",
  loginLimiter,
  login
);

// Authenticated users
router.get(
  "/me",
  requireAuth,
  getMe
);

// Admin-only route
router.get(
  "/admin-check",
  requireAuth,
  requireRoles("admin"),
  getAdminCheck
);

module.exports = router;