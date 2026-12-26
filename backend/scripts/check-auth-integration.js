require("dotenv").config();

const assert = require("node:assert/strict");

const {
  randomUUID,
  randomBytes,
} = require("node:crypto");

const app = require("../src/app");

const {
  query,
  closePool,
} = require("../src/config/database");

const {
  findByEmailForAuth,
} = require("../src/repositories/user.repository");

const {
  verifyAccessToken,
} = require("../src/utils/jwt.utils");

async function runTests() {
  console.log("--------------------------------");
  console.log("FitForge Authentication Integration Testing");
  console.log("--------------------------------");

  const testEmail =
    `auth-integration-${randomUUID()}@example.com`;

  const testPassword =
    randomBytes(24).toString("hex");

  const registrationData = {
    firstName: "Integration",
    lastName: "Customer",
    email: testEmail,
    password: testPassword,
    phone: null,
  };

  let server;
  let cleanupAllowed = false;

  const [before] = await query(
    "SELECT COUNT(*) AS total FROM users"
  );

  try {
    assert.equal(
      await findByEmailForAuth(testEmail),
      null
    );

    cleanupAllowed = true;

    // Start isolated test server
    server = await new Promise((resolve, reject) => {
      const instance = app.listen(
        0,
        "127.0.0.1",
        () => resolve(instance)
      );

      instance.once("error", reject);
    });

    const baseUrl =
      `http://127.0.0.1:${server.address().port}`;

    async function request(
      path,
      method = "GET",
      data,
      token
    ) {
      const headers = {};

      if (data !== undefined) {
        headers["Content-Type"] = "application/json";
      }

      if (token !== undefined) {
        headers.Authorization = `Bearer ${token}`;
      }

      const response = await fetch(
        `${baseUrl}${path}`,
        {
          method,
          headers,
          body:
            data === undefined
              ? undefined
              : JSON.stringify(data),
        }
      );

      return {
        status: response.status,
        body: await response.json(),
      };
    }

    // TEST 1: Complete customer registration
    const registration = await request(
      "/api/auth/register",
      "POST",
      registrationData
    );

    assert.equal(registration.status, 201);
    assert.equal(registration.body.success, true);

    const {
      user,
      accessToken: registrationToken,
    } = registration.body.data;

    assert.equal(user.email, testEmail);
    assert.equal(user.role, "customer");
    assert.equal(user.status, "active");

    console.log("TEST 1: Customer registration - PASS");

    // TEST 2: Registration token grants profile access
    const profile = await request(
      "/api/auth/me",
      "GET",
      undefined,
      registrationToken
    );

    assert.equal(profile.status, 200);
    assert.equal(profile.body.data.user.id, user.id);

    assert.equal(
      Object.hasOwn(
        profile.body.data.user,
        "password_hash"
      ),
      false
    );

    console.log("TEST 2: Registration token access - PASS");

    // TEST 3: Customer login
    const login = await request(
      "/api/auth/login",
      "POST",
      {
        email: testEmail,
        password: testPassword,
      }
    );

    assert.equal(login.status, 200);
    assert.equal(login.body.success, true);

    const loginToken = login.body.data.accessToken;

    const firstToken = verifyAccessToken(
      registrationToken
    );

    const secondToken = verifyAccessToken(loginToken);

    assert.equal(firstToken.userId, user.id);
    assert.equal(secondToken.userId, user.id);

    assert.ok(
      firstToken.tokenId !== secondToken.tokenId,
      "Tokens must have unique identifiers"
    );

    console.log("TEST 3: Customer login and token issuance - PASS");

    // TEST 4: Login token grants profile access
    const loginProfile = await request(
      "/api/auth/me",
      "GET",
      undefined,
      loginToken
    );

    assert.equal(loginProfile.status, 200);

    assert.equal(
      loginProfile.body.data.user.id,
      user.id
    );

    console.log("TEST 4: Login token access - PASS");

    // TEST 5: Customer cannot access admin endpoint
    for (const token of [
      registrationToken,
      loginToken,
    ]) {
      const adminAccess = await request(
        "/api/auth/admin-check",
        "GET",
        undefined,
        token
      );

      assert.equal(adminAccess.status, 403);
      assert.equal(adminAccess.body.success, false);
    }

    console.log("TEST 5: Admin access rejected - PASS");

    // Deactivate the test account
    await query(
      `
        UPDATE users
        SET status = 'inactive'
        WHERE id = ? AND email = ?
      `,
      [user.id, testEmail]
    );

    // TEST 6: Previously issued tokens are rejected
    for (const token of [
      registrationToken,
      loginToken,
    ]) {
      const inactiveAccess = await request(
        "/api/auth/me",
        "GET",
        undefined,
        token
      );

      assert.equal(inactiveAccess.status, 401);
    }

    console.log("TEST 6: Inactive account tokens rejected - PASS");

    // TEST 7: Inactive account cannot log in
    const inactiveLogin = await request(
      "/api/auth/login",
      "POST",
      {
        email: testEmail,
        password: testPassword,
      }
    );

    assert.equal(inactiveLogin.status, 401);

    assert.equal(
      inactiveLogin.body.message,
      "Invalid email or password"
    );

    console.log("TEST 7: Inactive account login rejected - PASS");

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

  // TEST 8: Database cleanup
  assert.equal(
    await findByEmailForAuth(testEmail),
    null
  );

  const [after] = await query(
    "SELECT COUNT(*) AS total FROM users"
  );

  assert.equal(after.total, before.total);

  console.log("TEST 8: Database cleanup - PASS");

  console.log("--------------------------------");
  console.log("All 8 authentication integration tests passed");
  console.log("--------------------------------");
}

runTests()
  .finally(() => closePool())
  .catch((error) => {
    console.error(
      "Authentication integration testing failed:",
      error.message
    );

    process.exitCode = 1;
  });