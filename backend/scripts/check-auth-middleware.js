require("dotenv").config();

const assert = require("node:assert/strict");
const { randomUUID } = require("node:crypto");

const jwt = require("jsonwebtoken");

const app = require("../src/app");

const {
  query,
  closePool,
} = require("../src/config/database");

const {
  createCustomer,
  findByEmailForAuth,
} = require("../src/repositories/user.repository");

const {
  hashPassword,
} = require("../src/utils/password.utils");

const {
  JWT_KEY,
  JWT_ISSUER,
  JWT_AUDIENCE,
  JWT_ALGORITHM,
} = require("../src/config/auth.config");

async function runTests() {
  console.log("--------------------------------");
  console.log("FitForge Authentication Middleware Testing");
  console.log("--------------------------------");

  const testEmail =
    `auth-middleware-${randomUUID()}@example.com`;

  const testPassword =
    "FitForge-Auth-Middleware-Test!";

  let server;
  let cleanupAllowed = false;

  try {
    // Ensure the test identity is unused
    assert.equal(
      await findByEmailForAuth(testEmail),
      null
    );

    cleanupAllowed = true;

    // Create temporary test customer
    const customer = await createCustomer({
      firstName: "Test",
      lastName: "Customer",
      email: testEmail,
      passwordHash: await hashPassword(testPassword),
      phone: null,
    });

    // Start isolated HTTP test server
    server = await new Promise((resolve, reject) => {
      const instance = app.listen(
        0,
        "127.0.0.1",
        () => resolve(instance)
      );

      instance.once("error", reject);
    });

    const port = server.address().port;
    const baseUrl = `http://127.0.0.1:${port}`;

    // Obtain access token through Login API
    const loginResponse = await fetch(
      `${baseUrl}/api/auth/login`,
      {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          email: testEmail,
          password: testPassword,
        }),
      }
    );

    assert.equal(loginResponse.status, 200);

    const loginBody = await loginResponse.json();
    const accessToken = loginBody.data.accessToken;

    // Helper function for protected API requests
    async function getMe(authorization) {
      const headers = {};

      if (authorization !== undefined) {
        headers.Authorization = authorization;
      }

      const response = await fetch(
        `${baseUrl}/api/auth/me`,
        {
          method: "GET",
          headers,
        }
      );

      return {
        status: response.status,
        headers: response.headers,
        body: await response.json(),
      };
    }

    function assertUnauthorized(response) {
      assert.equal(response.status, 401);
      assert.equal(response.body.success, false);

      assert.equal(
        response.body.message,
        "Authentication required"
      );

      assert.equal(
        response.headers.get("www-authenticate"),
        'Bearer realm="fitforge"'
      );
    }

    // TEST 1: Valid access token
    const valid = await getMe(
      `Bearer ${accessToken}`
    );

    assert.equal(valid.status, 200);
    assert.equal(valid.body.success, true);

    assert.equal(
      valid.body.data.user.id,
      customer.id
    );

    assert.equal(
      valid.body.data.user.email,
      testEmail
    );

    console.log("TEST 1: Valid access token - PASS");

    // TEST 2: Sensitive data excluded
    const publicUser = valid.body.data.user;

    assert.equal(
      Object.hasOwn(publicUser, "password_hash"),
      false
    );

    assert.equal(
      Object.hasOwn(publicUser, "password"),
      false
    );

    assert.equal(
      valid.headers.get("cache-control"),
      "no-store"
    );

    console.log("TEST 2: Safe response - PASS");

    // TEST 3: Missing Authorization header
    const missingHeader = await getMe();

    assertUnauthorized(missingHeader);

    console.log("TEST 3: Missing authorization rejected - PASS");

    // TEST 4: Incorrect authentication scheme
    const invalidScheme = await getMe(
      `Basic ${accessToken}`
    );

    assertUnauthorized(invalidScheme);

    console.log("TEST 4: Invalid authentication scheme rejected - PASS");

    // TEST 5: Malformed token
    const malformedToken = await getMe(
      "Bearer invalid-token"
    );

    assertUnauthorized(malformedToken);

    console.log("TEST 5: Malformed token rejected - PASS");

    // TEST 6: Modified token signature
    const parts = accessToken.split(".");

    parts[2] =
      (parts[2][0] === "A" ? "B" : "A") +
      parts[2].slice(1);

    const tamperedToken = await getMe(
      `Bearer ${parts.join(".")}`
    );

    assertUnauthorized(tamperedToken);

    console.log("TEST 6: Modified token rejected - PASS");

    // TEST 7: Expired token
    const expiredToken = jwt.sign(
      {
        iat: Math.floor(Date.now() / 1000) - 120,
      },
      JWT_KEY,
      {
        algorithm: JWT_ALGORITHM,
        subject: String(customer.id),
        issuer: JWT_ISSUER,
        audience: JWT_AUDIENCE,
        expiresIn: 60,
        jwtid: randomUUID(),
      }
    );

    const expired = await getMe(
      `Bearer ${expiredToken}`
    );

    assertUnauthorized(expired);

    console.log("TEST 7: Expired token rejected - PASS");

    // TEST 8: Case-insensitive Bearer scheme
    const lowercaseBearer = await getMe(
      `bearer ${accessToken}`
    );

    assert.equal(lowercaseBearer.status, 200);

    console.log("TEST 8: Bearer scheme normalization - PASS");

    // TEST 9: Current database information
    await query(
      "UPDATE users SET first_name = ? WHERE id = ? AND email = ?",
      ["Updated Test", customer.id, testEmail]
    );

    const updated = await getMe(
      `Bearer ${accessToken}`
    );

    assert.equal(updated.status, 200);

    assert.equal(
      updated.body.data.user.first_name,
      "Updated Test"
    );

    console.log("TEST 9: Current database information - PASS");

    // TEST 10: Inactive account
    await query(
      "UPDATE users SET status = 'inactive' WHERE id = ? AND email = ?",
      [customer.id, testEmail]
    );

    const inactive = await getMe(
      `Bearer ${accessToken}`
    );

    assertUnauthorized(inactive);

    console.log("TEST 10: Inactive account rejected - PASS");

    // TEST 11: Deleted account
    await query(
      "DELETE FROM users WHERE id = ? AND email = ?",
      [customer.id, testEmail]
    );

    const deleted = await getMe(
      `Bearer ${accessToken}`
    );

    assertUnauthorized(deleted);

    console.log("TEST 11: Deleted account rejected - PASS");

  } finally {
    try {
      if (server) {
        await new Promise((resolve, reject) => {
          server.close((error) => {
            if (error) {
              reject(error);
            } else {
              resolve();
            }
          });
        });
      }
    } finally {
      if (cleanupAllowed) {
        await query(
          "DELETE FROM users WHERE email = ?",
          [testEmail]
        );
      }
    }
  }

  // TEST 12: Cleanup verification
  assert.equal(
    await findByEmailForAuth(testEmail),
    null
  );

  console.log("TEST 12: Test account cleanup - PASS");

  console.log("--------------------------------");
  console.log("All 12 authentication middleware tests passed");
  console.log("--------------------------------");
}

runTests()
  .finally(() => closePool())
  .catch((error) => {
    console.error(
      "Authentication middleware testing failed:",
      error.message
    );

    process.exitCode = 1;
  });