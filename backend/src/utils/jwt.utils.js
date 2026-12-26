const jwt = require("jsonwebtoken");
const { randomUUID } = require("node:crypto");

const {
  JWT_KEY,
  JWT_ISSUER,
  JWT_AUDIENCE,
  JWT_EXPIRES_IN,
  JWT_ALGORITHM,
} = require("../config/auth.config");

// Validate database user ID
function isValidUserId(userId) {
  return (
    Number.isSafeInteger(userId) &&
    userId > 0 &&
    userId <= 4294967295
  );
}

// Generate access token
function generateAccessToken(userId) {
  if (!isValidUserId(userId)) {
    throw new Error("Invalid user ID");
  }

  return jwt.sign({}, JWT_KEY, {
    algorithm: JWT_ALGORITHM,
    subject: String(userId),
    issuer: JWT_ISSUER,
    audience: JWT_AUDIENCE,
    expiresIn: JWT_EXPIRES_IN,
    jwtid: randomUUID(),
  });
}

// Verify access token
function verifyAccessToken(token) {
  if (typeof token !== "string" || !token) {
    throw new Error("Access token is required");
  }

  const payload = jwt.verify(token, JWT_KEY, {
    algorithms: [JWT_ALGORITHM],
    issuer: JWT_ISSUER,
    audience: JWT_AUDIENCE,
  });

  if (
    typeof payload !== "object" ||
    payload === null ||
    typeof payload.sub !== "string" ||
    !/^[1-9]\d*$/.test(payload.sub)
  ) {
    throw new Error("Invalid token payload");
  }

  const userId = Number(payload.sub);

  if (
    !isValidUserId(userId) ||
    !Number.isInteger(payload.iat) ||
    !Number.isInteger(payload.exp) ||
    payload.exp <= payload.iat ||
    typeof payload.jti !== "string" ||
    !payload.jti
  ) {
    throw new Error("Invalid token claims");
  }

  return {
    userId,
    tokenId: payload.jti,
  };
}

module.exports = {
  generateAccessToken,
  verifyAccessToken,
};