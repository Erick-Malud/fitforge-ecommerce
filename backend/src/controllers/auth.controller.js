const authService = require("../services/auth.service");

// POST /api/auth/register
async function register(req, res, next) {
  try {
    const result = await authService.registerCustomer(
      req.body
    );

    res.status(201).json({
      success: true,
      message: "Customer registered successfully",
      data: result,
    });
  } catch (error) {
    next(error);
  }
}

// POST /api/auth/login
async function login(req, res, next) {
  try {
    const result = await authService.login(req.body);

    res.status(200).json({
      success: true,
      message: "Login successful",
      data: result,
    });
  } catch (error) {
    next(error);
  }
}

// GET /api/auth/me
function getMe(req, res) {
  res.status(200).json({
    success: true,
    message: "Authenticated user retrieved successfully",
    data: {
      user: req.user,
    },
  });
}

// GET /api/auth/admin-check
function getAdminCheck(req, res) {
  res.status(200).json({
    success: true,
    message: "Admin access granted",
    data: {
      userId: req.user.id,
      role: req.user.role,
    },
  });
}

module.exports = {
  register,
  login,
  getMe,
  getAdminCheck,
};