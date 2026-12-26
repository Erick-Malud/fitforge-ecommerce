require("dotenv").config();

const assert = require("node:assert/strict");
const { randomUUID } = require("node:crypto");

const app = require("../src/app");

const {
  query,
  closePool,
} = require("../src/config/database");

const {
  findByEmailForAuth,
} = require("../src/repositories/user.repository");

const {
  verifyPassword,
} = require("../src/utils/password.utils");

const {
  verifyAccessToken,
} = require("../src/utils/jwt.utils");

async function runTests() {
  console.log("--------------------------------");
  console.log("FitForge Registration API Testing");
  console.log("--------------------------------");

  const testEmail =
    `registration-api-${randomUUID()}@example.com`;

  const testPassword = "FitForge-Registration-API-Test!";

  const registrationData = {
    firstName: "Test",
    lastName: "Customer",
    email: testEmail,
    password: testPassword,
    phone: "0400000000",
  };

  let server;
  let cleanupAllowed = false;

  try {
    // Ensure this is a new test identity
    assert.equal(
      await findByEmailForAuth(testEmail),
      null
    );

    cleanupAllowed = true;

    // Start an isolated test server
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

    async function register(data) {
      const response = await fetch(
        `${baseUrl}/api/auth/register`,
        {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
          },
          body: JSON.stringify(data),
        }
      );

      return {
        status: response.status,
        headers: response.headers,
        body: await response.json(),
      };
    }

    // TEST 1: Successful registration
    const registered = await register(registrationData);

    assert.equal(registered.status, 201);
    assert.equal(registered.body.success, true);

    const { user, accessToken } = registered.body.data;

    assert.equal(user.email, testEmail);
    assert.equal(user.role, "customer");
    assert.equal(user.status, "active");

    console.log("TEST 1: Successful registration - PASS");

    // TEST 2: Valid access token
    assert.equal(
      verifyAccessToken(accessToken).userId,
      user.id
    );

    console.log("TEST 2: Valid access token - PASS");

    // TEST 3: Safe response
    assert.equal(
      Object.hasOwn(user, "password_hash"),
      false
    );

    assert.equal(
      Object.hasOwn(user, "password"),
      false
    );

    assert.equal(
      registered.headers.get("cache-control"),
      "no-store"
    );

    console.log("TEST 3: Safe response - PASS");

    // TEST 4: Database persistence
    const storedUser = await findByEmailForAuth(testEmail);

    assert.ok(storedUser);
    assert.equal(storedUser.id, user.id);

    assert.equal(
      await verifyPassword(
        testPassword,
        storedUser.password_hash
      ),
      true
    );

    console.log("TEST 4: Database persistence - PASS");

    // TEST 5: Duplicate email
    const duplicate = await register(registrationData);

    assert.equal(duplicate.status, 409);
    assert.equal(duplicate.body.success, false);

    console.log("TEST 5: Duplicate email rejected - PASS");

    // TEST 6: Invalid email
    const invalidEmail = await register({
      ...registrationData,
      email: "invalid-email",
    });

    assert.equal(invalidEmail.status, 400);

    console.log("TEST 6: Invalid email rejected - PASS");

    // TEST 7: Weak password
    const weakPassword = await register({
      ...registrationData,
      password: "short",
    });

    assert.equal(weakPassword.status, 400);

    console.log("TEST 7: Weak password rejected - PASS");

    // TEST 8: Unauthorized role
    const invalidRole = await register({
      ...registrationData,
      role: "admin",
    });

    assert.equal(invalidRole.status, 400);

    console.log("TEST 8: Unauthorized role rejected - PASS");

    // TEST 9: Unauthorized status
    const invalidStatus = await register({
      ...registrationData,
      status: "active",
    });

    assert.equal(invalidStatus.status, 400);

    console.log("TEST 9: Unauthorized status rejected - PASS");

    // TEST 10: Malformed JSON
    const malformed = await fetch(
      `${baseUrl}/api/auth/register`,
      {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: '{"email":',
      }
    );

    assert.equal(malformed.status, 400);

    const malformedBody = await malformed.json();

    assert.equal(malformedBody.success, false);
    assert.equal(malformedBody.message, "Invalid request");

    console.log("TEST 10: Malformed JSON rejected - PASS");

    // TEST 11: Registration rate limiting
    const requestSeven = await register({});
    const requestEight = await register({});

    assert.equal(requestSeven.status, 400);
    assert.equal(requestEight.status, 400);

    const limited = await register(registrationData);

    assert.equal(limited.status, 429);
    assert.equal(limited.body.success, false);
    assert.ok(limited.headers.get("retry-after"));

    console.log("TEST 11: Rate limiting - PASS");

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
        // Delete only the generated test account
        await query(
          "DELETE FROM users WHERE email = ?",
          [testEmail]
        );
      }
    }
  }

  // TEST 12: Test account cleanup
  assert.equal(
    await findByEmailForAuth(testEmail),
    null
  );

  console.log("TEST 12: Test account cleanup - PASS");

  console.log("--------------------------------");
  console.log("All 12 registration API tests passed");
  console.log("--------------------------------");
}

runTests()
  .finally(() => closePool())
  .catch((error) => {
    console.error(
      "Registration API testing failed:",
      error.message
    );

    process.exitCode = 1;
  });