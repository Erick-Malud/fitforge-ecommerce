const bcrypt = require("bcryptjs");

// Password configuration
const BCRYPT_ROUNDS = Number(
  process.env.BCRYPT_ROUNDS || 12
);

const MIN_PASSWORD_LENGTH = 15;
const MAX_PASSWORD_BYTES = 72;

// Validate bcrypt configuration
if (
  !Number.isInteger(BCRYPT_ROUNDS) ||
  BCRYPT_ROUNDS < 10 ||
  BCRYPT_ROUNDS > 14
) {
  throw new Error("Invalid bcrypt rounds configuration");
}

// Validate new passwords
function validateNewPassword(password) {
  if (typeof password !== "string") {
    return "Password must be a string";
  }

  if ([...password].length < MIN_PASSWORD_LENGTH) {
    return "Password must contain at least 15 characters";
  }

  if (
    Buffer.byteLength(password, "utf8") >
    MAX_PASSWORD_BYTES
  ) {
    return "Password must not exceed 72 bytes";
  }

  return null;
}

// Hash a new password
async function hashPassword(password) {
  const validationError = validateNewPassword(password);

  if (validationError) {
    throw new Error(validationError);
  }

  return bcrypt.hash(password, BCRYPT_ROUNDS);
}

// Compare a password with a stored hash
async function verifyPassword(password, passwordHash) {
  if (
    typeof password !== "string" ||
    typeof passwordHash !== "string" ||
    password.length === 0 ||
    passwordHash.length !== 60
  ) {
    return false;
  }

  if (
    Buffer.byteLength(password, "utf8") >
    MAX_PASSWORD_BYTES
  ) {
    return false;
  }

  try {
    return await bcrypt.compare(
      password,
      passwordHash
    );
  } catch {
    return false;
  }
}

module.exports = {
  validateNewPassword,
  hashPassword,
  verifyPassword,
};