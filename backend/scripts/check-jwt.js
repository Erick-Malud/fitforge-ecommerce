require("dotenv").config();

const assert = require("node:assert/strict");
const jwt = require("jsonwebtoken");
const { randomUUID } = require("node:crypto");

const {
  generateAccessToken,
  verifyAccessToken,
} = require("../src/utils/jwt.utils");

const {
  JWT_KEY,
  JWT_ISSUER,
  JWT_AUDIENCE,
  JWT_EXPIRES_IN,
} = require("../src/config/auth.config");

function createTestToken(overrides = {}) {
  return jwt.sign({}, JWT_KEY, {
    algorithm: "HS256",
    subject: "1",
    issuer: JWT_ISSUER,
    audience: JWT_AUDIENCE,
    expiresIn: JWT_EXPIRES_IN,
    jwtid: randomUUID(),
    ...overrides,
  });
}

function runJWTTests() {
  console.log("--------------------------------");
  console.log("FitForge JWT Utility Testing");
  console.log("--------------------------------");

  // TEST 1: Token generation
  const token = generateAccessToken(1);

  assert.equal(token.split(".").length, 3);

  console.log("TEST 1: Token generation - PASS");

  // TEST 2: Valid token verification
  const verified = verifyAccessToken(token);

  assert.equal(verified.userId, 1);
  assert.ok(verified.tokenId);

  console.log("TEST 2: Valid token verification - PASS");

  // TEST 3: Invalid token rejection
  assert.throws(
    () => verifyAccessToken("invalid-token")
  );

  console.log("TEST 3: Invalid token rejected - PASS");

  // TEST 4: Modified token rejection
  const parts = token.split(".");

  parts[2] =
    (parts[2][0] === "A" ? "B" : "A") +
    parts[2].slice(1);

  const modifiedToken = parts.join(".");

  assert.throws(
    () => verifyAccessToken(modifiedToken)
  );

  console.log("TEST 4: Modified token rejected - PASS");

  // TEST 5: Expired token rejection
  const expiredToken = createTestToken({
    expiresIn: -1,
  });

  assert.throws(
    () => verifyAccessToken(expiredToken),
    { name: "TokenExpiredError" }
  );

  console.log("TEST 5: Expired token rejected - PASS");

  // TEST 6: Invalid issuer rejection
  const wrongIssuer = createTestToken({
    issuer: "invalid-issuer",
  });

  assert.throws(
    () => verifyAccessToken(wrongIssuer)
  );

  console.log("TEST 6: Invalid issuer rejected - PASS");

  // TEST 7: Invalid audience rejection
  const wrongAudience = createTestToken({
    audience: "invalid-audience",
  });

  assert.throws(
    () => verifyAccessToken(wrongAudience)
  );

  console.log("TEST 7: Invalid audience rejected - PASS");

  // TEST 8: Invalid algorithm rejection
  const wrongAlgorithm = createTestToken({
    algorithm: "HS384",
  });

  assert.throws(
    () => verifyAccessToken(wrongAlgorithm)
  );

  console.log("TEST 8: Invalid algorithm rejected - PASS");

  // TEST 9: Missing expiration rejection
  const noExpiryToken = jwt.sign({}, JWT_KEY, {
    algorithm: "HS256",
    subject: "1",
    issuer: JWT_ISSUER,
    audience: JWT_AUDIENCE,
    jwtid: randomUUID(),
  });

  assert.throws(
    () => verifyAccessToken(noExpiryToken)
  );

  console.log("TEST 9: Missing expiration rejected - PASS");

  // TEST 10: Invalid user ID rejection
  assert.throws(
    () => generateAccessToken(-1)
  );

  const invalidUserToken = createTestToken({
    subject: "invalid-user",
  });

  assert.throws(
    () => verifyAccessToken(invalidUserToken)
  );

  console.log("TEST 10: Invalid user ID rejected - PASS");

  console.log("--------------------------------");
  console.log("All 10 JWT tests passed");
  console.log("--------------------------------");
}

try {
  runJWTTests();
} catch (error) {
  console.error("JWT testing failed:", error.message);
  process.exitCode = 1;
}