require("dotenv").config();

const assert = require("node:assert/strict");
const { randomUUID } = require("node:crypto");

const {
  getConnection,
  closePool,
} = require("../src/config/database");

const {
  createUserRepository,
  findByEmailForAuth,
} = require("../src/repositories/user.repository");

const {
  createAuthService,
} = require("../src/services/auth.service");

const {
  verifyPassword,
} = require("../src/utils/password.utils");

const {
  verifyAccessToken,
} = require("../src/utils/jwt.utils");

async function runTests() {
  console.log("--------------------------------");
  console.log("FitForge Authentication Service Testing");
  console.log("--------------------------------");

  const testEmail =
    `auth-service-${randomUUID()}@example.com`;

  const testPassword = "FitForge-Auth-Service-Test!";

  const connection = await getConnection();

  try {
    await connection.beginTransaction();

    const execute = async (sql, params = []) => {
      const [result] = await connection.execute(
        sql,
        params
      );

      return result;
    };

    const repository = createUserRepository(execute);

    const authService = createAuthService(repository);

    const registrationData = {
      firstName: "Test",
      lastName: "Customer",
      email: testEmail,
      password: testPassword,
      phone: "0400000000",
    };

    // TEST 1: Customer registration
    const registered = await authService.registerCustomer(
      registrationData
    );

    assert.ok(registered.user.id);
    assert.equal(registered.user.email, testEmail);
    assert.equal(registered.user.role, "customer");
    assert.equal(registered.user.status, "active");

    console.log("TEST 1: Customer registration - PASS");

    // TEST 2: Password stored as hash
    const storedUser =
      await repository.findByEmailForAuth(testEmail);

    assert.notEqual(
      storedUser.password_hash,
      testPassword
    );

    assert.equal(
      await verifyPassword(
        testPassword,
        storedUser.password_hash
      ),
      true
    );

    console.log("TEST 2: Password hashing - PASS");

    // TEST 3: Registration access token
    const registeredToken = verifyAccessToken(
      registered.accessToken
    );

    assert.equal(
      registeredToken.userId,
      registered.user.id
    );

    console.log("TEST 3: Registration access token - PASS");

    // TEST 4: Duplicate email
    await assert.rejects(
      () => authService.registerCustomer(registrationData),
      { statusCode: 409 }
    );

    console.log("TEST 4: Duplicate email rejected - PASS");

    // TEST 5: Invalid password
    await assert.rejects(
      () =>
        authService.registerCustomer({
          ...registrationData,
          password: "short",
        }),
      { statusCode: 400 }
    );

    console.log("TEST 5: Invalid password rejected - PASS");

    // TEST 6: Invalid email
    await assert.rejects(
      () =>
        authService.registerCustomer({
          ...registrationData,
          email: "invalid-email",
        }),
      { statusCode: 400 }
    );

    console.log("TEST 6: Invalid email rejected - PASS");

    // TEST 7: Unauthorized role and status assignment
    for (const extra of [
      { role: "admin" },
      { status: "active" },
    ]) {
      await assert.rejects(
        () =>
          authService.registerCustomer({
            ...registrationData,
            ...extra,
          }),
        { statusCode: 400 }
      );
    }

    console.log("TEST 7: Privilege escalation rejected - PASS");

    // TEST 8: Successful login
    const loggedIn = await authService.login({
      email: testEmail.toUpperCase(),
      password: testPassword,
    });

    assert.equal(
      loggedIn.user.id,
      registered.user.id
    );

    assert.equal(
      verifyAccessToken(loggedIn.accessToken).userId,
      registered.user.id
    );

    console.log("TEST 8: Successful login - PASS");

    // TEST 9: Incorrect password
    await assert.rejects(
      () =>
        authService.login({
          email: testEmail,
          password: "Incorrect-Password!",
        }),
      {
        statusCode: 401,
        message: "Invalid email or password",
      }
    );

    console.log("TEST 9: Incorrect password rejected - PASS");

    // TEST 10: Unknown account
    await assert.rejects(
      () =>
        authService.login({
          email: `unknown-${randomUUID()}@example.com`,
          password: testPassword,
        }),
      {
        statusCode: 401,
        message: "Invalid email or password",
      }
    );

    console.log("TEST 10: Unknown account rejected - PASS");

    // TEST 11: Inactive account
    await execute(
      "UPDATE users SET status = 'inactive' WHERE id = ?",
      [registered.user.id]
    );

    await assert.rejects(
      () =>
        authService.login({
          email: testEmail,
          password: testPassword,
        }),
      {
        statusCode: 401,
        message: "Invalid email or password",
      }
    );

    console.log("TEST 11: Inactive account rejected - PASS");

    // TEST 12: Sensitive data excluded
    for (const response of [registered, loggedIn]) {
      assert.equal(
        Object.hasOwn(response.user, "password_hash"),
        false
      );

      assert.equal(
        Object.hasOwn(response.user, "password"),
        false
      );
    }

    console.log("TEST 12: Sensitive data excluded - PASS");

  } finally {
    try {
      await connection.rollback();
      connection.release();
    } catch (error) {
      connection.destroy();
      throw error;
    }
  }

  // TEST 13: Transaction rollback
  const remainingUser = await findByEmailForAuth(testEmail);

  assert.equal(remainingUser, null);

  console.log("TEST 13: Transaction rollback - PASS");

  console.log("--------------------------------");
  console.log("All 13 authentication service tests passed");
  console.log("--------------------------------");
}

runTests()
  .finally(() => closePool())
  .catch((error) => {
    console.error(
      "Authentication service testing failed:",
      error.message
    );

    process.exitCode = 1;
  });
