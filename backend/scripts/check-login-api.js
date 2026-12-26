require("dotenv").config();

const assert = require("node:assert/strict");
const { randomUUID } = require("node:crypto");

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
  verifyAccessToken,
} = require("../src/utils/jwt.utils");

async function runTests() {
  console.log("--------------------------------");
  console.log("FitForge Login API Testing");
  console.log("--------------------------------");

  const customerEmail =
    `login-customer-${randomUUID()}@example.com`;

  const adminEmail =
    `login-admin-${randomUUID()}@example.com`;

  const testPassword = "FitForge-Login-API-Test!";

  let server;
  let cleanupAllowed = false;

  try {
    // Verify test identities are unused
    assert.equal(
      await findByEmailForAuth(customerEmail),
      null
    );

    assert.equal(
      await findByEmailForAuth(adminEmail),
      null
    );

    cleanupAllowed = true;

    // Create temporary customer
    const customer = await createCustomer({
      firstName: "Test",
      lastName: "Customer",
      email: customerEmail,
      passwordHash: await hashPassword(testPassword),
      phone: null,
    });

    // Create temporary admin
    const admin = await createCustomer({
      firstName: "Test",
      lastName: "Admin",
      email: adminEmail,
      passwordHash: await hashPassword(testPassword),
      phone: null,
    });

    await query(
      "UPDATE users SET role = 'admin' WHERE id = ? AND email = ?",
      [admin.id, adminEmail]
    );

    // Start isolated test server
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

    async function login(data) {
      const response = await fetch(
        `${baseUrl}/api/auth/login`,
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

    // TEST 1: Successful customer login
    const customerLogin = await login({
      email: customerEmail,
      password: testPassword,
    });

    assert.equal(customerLogin.status, 200);
    assert.equal(customerLogin.body.success, true);

    const customerData = customerLogin.body.data;

    assert.equal(customerData.user.id, customer.id);
    assert.equal(customerData.user.role, "customer");
    assert.equal(customerData.user.status, "active");

    console.log("TEST 1: Customer login - PASS");

    // TEST 2: Valid access token
    const token = verifyAccessToken(
      customerData.accessToken
    );

    assert.equal(token.userId, customer.id);

    console.log("TEST 2: Valid access token - PASS");

    // TEST 3: Sensitive information excluded
    assert.equal(
      Object.hasOwn(customerData.user, "password_hash"),
      false
    );

    assert.equal(
      Object.hasOwn(customerData.user, "password"),
      false
    );

    assert.equal(
      customerLogin.headers.get("cache-control"),
      "no-store"
    );

    console.log("TEST 3: Safe response - PASS");

    // TEST 4: Email normalization
    const normalizedLogin = await login({
      email: customerEmail.toUpperCase(),
      password: testPassword,
    });

    assert.equal(normalizedLogin.status, 200);

    assert.equal(
      normalizedLogin.body.data.user.id,
      customer.id
    );

    console.log("TEST 4: Email normalization - PASS");

    // TEST 5: Admin login
    const adminLogin = await login({
      email: adminEmail,
      password: testPassword,
    });

    assert.equal(adminLogin.status, 200);
    assert.equal(adminLogin.body.data.user.role, "admin");

    assert.equal(
      verifyAccessToken(
        adminLogin.body.data.accessToken
      ).userId,
      admin.id
    );

    console.log("TEST 5: Admin login - PASS");

    // TEST 6: Incorrect password
    const wrongPassword = await login({
      email: customerEmail,
      password: "Incorrect-Password!",
    });

    assert.equal(wrongPassword.status, 401);

    assert.equal(
      wrongPassword.body.message,
      "Invalid email or password"
    );

    console.log("TEST 6: Incorrect password rejected - PASS");

    // TEST 7: Unknown account
    const unknownAccount = await login({
      email: `unknown-${randomUUID()}@example.com`,
      password: testPassword,
    });

    assert.equal(unknownAccount.status, 401);

    assert.deepEqual(
      unknownAccount.body,
      wrongPassword.body
    );

    console.log("TEST 7: Unknown account rejected - PASS");

    // TEST 8: Inactive account
    await query(
      "UPDATE users SET status = 'inactive' WHERE id = ? AND email = ?",
      [customer.id, customerEmail]
    );

    const inactiveAccount = await login({
      email: customerEmail,
      password: testPassword,
    });

    assert.equal(inactiveAccount.status, 401);

    assert.deepEqual(
      inactiveAccount.body,
      wrongPassword.body
    );

    console.log("TEST 8: Inactive account rejected - PASS");

    // TEST 9: Invalid email
    const invalidEmail = await login({
      email: "invalid-email",
      password: testPassword,
    });

    assert.equal(invalidEmail.status, 400);

    console.log("TEST 9: Invalid email rejected - PASS");

    // TEST 10: Missing password
    const missingPassword = await login({
      email: adminEmail,
    });

    assert.equal(missingPassword.status, 400);

    console.log("TEST 10: Missing password rejected - PASS");

    // TEST 11: Oversized password
    const oversizedPassword = await login({
      email: adminEmail,
      password: "a".repeat(73),
    });

    assert.equal(oversizedPassword.status, 400);

    console.log("TEST 11: Oversized password rejected - PASS");

    // TEST 12: Malformed JSON
    const malformed = await fetch(
      `${baseUrl}/api/auth/login`,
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

    console.log("TEST 12: Malformed JSON rejected - PASS");

    // TEST 13: Login rate limiting
    const tenthRequest = await login({
      email: adminEmail,
      password: testPassword,
    });

    assert.equal(tenthRequest.status, 200);

    const limited = await login({
      email: adminEmail,
      password: testPassword,
    });

    assert.equal(limited.status, 429);
    assert.equal(limited.body.success, false);
    assert.ok(limited.headers.get("retry-after"));

    console.log("TEST 13: Rate limiting - PASS");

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
        // Delete only generated test accounts
        await query(
          "DELETE FROM users WHERE email IN (?, ?)",
          [customerEmail, adminEmail]
        );
      }
    }
  }

  // TEST 14: Cleanup verification
  assert.equal(
    await findByEmailForAuth(customerEmail),
    null
  );

  assert.equal(
    await findByEmailForAuth(adminEmail),
    null
  );

  console.log("TEST 14: Test account cleanup - PASS");

  console.log("--------------------------------");
  console.log("All 14 login API tests passed");
  console.log("--------------------------------");
}

runTests()
  .finally(() => closePool())
  .catch((error) => {
    console.error(
      "Login API testing failed:",
      error.message
    );

    process.exitCode = 1;
  });