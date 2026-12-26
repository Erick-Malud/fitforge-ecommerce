const AppError = require("../utils/app-error");

const {
  verifyAccessToken,
} = require("../utils/jwt.utils");

const {
  findById,
} = require("../repositories/user.repository");

function unauthorized(res, next) {
  res.setHeader(
    "WWW-Authenticate",
    'Bearer realm="fitforge"'
  );

  return next(
    new AppError(401, "Authentication required")
  );
}

async function requireAuth(req, res, next) {
  // Read Authorization header
  const authorization = req.get("Authorization");

  if (
    !authorization ||
    authorization.length > 4096
  ) {
    return unauthorized(res, next);
  }

  // Extract Bearer token
  const match = authorization.match(
    /^Bearer +([^\s,]+)$/i
  );

  if (!match) {
    return unauthorized(res, next);
  }

  const token = match[1];

  let payload;

  // Verify token
  try {
    payload = verifyAccessToken(token);
  } catch {
    return unauthorized(res, next);
  }

  try {
    // Read current user information from database
    const user = await findById(payload.userId);

    // Reject deleted or inactive users
    if (!user || user.status !== "active") {
      return unauthorized(res, next);
    }

    // Attach authenticated user to the request
    req.user = user;

    req.auth = {
      userId: payload.userId,
      tokenId: payload.tokenId,
    };

    next();
  } catch (error) {
    next(error);
  }
}

module.exports = {
  requireAuth,
};