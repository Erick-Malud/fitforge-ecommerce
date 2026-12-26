const AppError = require("../utils/app-error");

const {
  validateNewPassword,
} = require("../utils/password.utils");

function validateBody(input) {
  if (
    !input ||
    typeof input !== "object" ||
    Array.isArray(input)
  ) {
    throw new AppError(400, "Invalid request body");
  }
}

function validateName(value, fieldName) {
  if (typeof value !== "string") {
    throw new AppError(400, `${fieldName} is required`);
  }

  const name = value.trim();

  if (!name || [...name].length > 100) {
    throw new AppError(
      400,
      `${fieldName} must contain 1 to 100 characters`
    );
  }

  return name;
}

function validateEmail(value) {
  if (typeof value !== "string") {
    throw new AppError(400, "Email is required");
  }

  const email = value.trim().toLowerCase();

  const emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

  if (
    email.length > 255 ||
    !emailPattern.test(email)
  ) {
    throw new AppError(400, "Invalid email address");
  }

  return email;
}

function validatePhone(value) {
  if (value === undefined || value === null) {
    return null;
  }

  if (typeof value !== "string") {
    throw new AppError(400, "Invalid phone number");
  }

  const phone = value.trim();

  if (phone.length > 30) {
    throw new AppError(
      400,
      "Phone number must not exceed 30 characters"
    );
  }

  return phone || null;
}

function validateRegistration(input) {
  validateBody(input);

  // Prevent privilege escalation
  if (
    Object.hasOwn(input, "role") ||
    Object.hasOwn(input, "status")
  ) {
    throw new AppError(
      400,
      "Role and status cannot be assigned during registration"
    );
  }

  const firstName = validateName(
    input.firstName,
    "First name"
  );

  const lastName = validateName(
    input.lastName,
    "Last name"
  );

  const email = validateEmail(input.email);

  const passwordError = validateNewPassword(
    input.password
  );

  if (passwordError) {
    throw new AppError(400, passwordError);
  }

  const phone = validatePhone(input.phone);

  return {
    firstName,
    lastName,
    email,
    password: input.password,
    phone,
  };
}

function validateLogin(input) {
  validateBody(input);

  const email = validateEmail(input.email);

  if (
    typeof input.password !== "string" ||
    input.password.length === 0 ||
    Buffer.byteLength(input.password, "utf8") > 72
  ) {
    throw new AppError(400, "Invalid password input");
  }

  return {
    email,
    password: input.password,
  };
}

module.exports = {
  validateRegistration,
  validateLogin,
};