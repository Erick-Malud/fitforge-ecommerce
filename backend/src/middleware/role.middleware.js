const AppError = require("../utils/app-error");

const VALID_ROLES = new Set([
  "customer",
  "admin",
]);

function requireRoles(...allowedRoles) {
  // Validate middleware configuration
  if (
    allowedRoles.length === 0 ||
    allowedRoles.some(
      (role) => !VALID_ROLES.has(role)
    )
  ) {
    throw new Error(
      "Invalid role authorization configuration"
    );
  }

  const permittedRoles = new Set(allowedRoles);

  return function roleAuthorization(req, res, next) {
    // Ensure authentication has been completed
    if (
      !req.user ||
      !req.auth ||
      req.auth.userId !== req.user.id ||
      req.user.status !== "active"
    ) {
      res.setHeader(
        "WWW-Authenticate",
        'Bearer realm="fitforge"'
      );

      return next(
        new AppError(
          401,
          "Authentication required"
        )
      );
    }

    // Verify the user's current database role
    if (!permittedRoles.has(req.user.role)) {
      return next(
        new AppError(
          403,
          "Access denied. Insufficient permissions"
        )
      );
    }

    next();
  };
}

module.exports = {
  requireRoles,
};