require("dotenv").config();

const assert = require("node:assert/strict");
const { randomUUID } = require("node:crypto");

const {
  getConnection,
  closePool,
} = require("../src/config/database");

const userRepository = require(
  "../src/repositories/user.repository"
);

const {
  hashPassword,
  verifyPassword,
} = require("../src/utils/password.utils");

async function runRepositoryTests() {
  const testEmail =
    `repository-${randomUUID()}@example.com`;

  const testPassword = "FitForge-Repository-Test!";

  console.log("--------------------------------");
  console.log("FitForge User Repository Testing");
  console.log("--------------------------------");

  const connection = await getConnection();

  try {
    await connection.beginTransaction();

    // Execute repository queries on one connection
    const execute = async (sql, params = []) => {
      const [result] = await connection.execute(
        sql,
        params
      );

      return result;
    };

    const repository =
      userRepository.createUserRepository(execute);

    // Find an existing seed user
    const existingUsers = await execute(`
      SELECT id, email
      FROM users
      ORDER BY id
      LIMIT 1
    `);

    assert.ok(existingUsers.length > 0);

    const existingUser = existingUsers[0];

    // TEST 1: Find existing user by ID
    const user = await repository.findById(
      existingUser.id
    );

    assert.ok(user);
    assert.equal(user.id, existingUser.id);

    assert.equal(
      Object.hasOwn(user, "password_hash"),
      false
    );

    console.log(
      "TEST 1: Find user by ID - PASS"
    );

    // TEST 2: Find existing user by email
    const authUser =
      await repository.findByEmailForAuth(
        existingUser.email
      );

    assert.ok(authUser);
    assert.equal(authUser.id, existingUser.id);

    assert.equal(
      typeof authUser.password_hash,
      "string"
    );

    console.log(
      "TEST 2: Find user by email - PASS"
    );

    // TEST 3: Non-existent user
    const missingUser =
      await repository.findByEmailForAuth(
        testEmail
      );

    assert.equal(missingUser, null);

    console.log(
      "TEST 3: Non-existent user - PASS"
    );

    // TEST 4: Parameterized query
    const specialEmail =
      "unknown'email@example.com";

    const specialUser =
      await repository.findByEmailForAuth(
        specialEmail
      );

    assert.equal(specialUser, null);

    console.log(
      "TEST 4: Parameterized query - PASS"
    );

    // TEST 5: Create a customer
    const passwordHash =
      await hashPassword(testPassword);

    const customerData = {
      firstName: "Repository",
      lastName: "Test",
      email: testEmail,
      passwordHash,
      phone: null,
    };

    const newUser =
      await repository.createCustomer(
        customerData
      );

    assert.ok(newUser.id);
    assert.equal(newUser.email, testEmail);
    assert.equal(newUser.role, "customer");
    assert.equal(newUser.status, "active");

    assert.equal(
      Object.hasOwn(newUser, "password_hash"),
      false
    );

    console.log(
      "TEST 5: Create customer - PASS"
    );

    // TEST 6: Verify stored password
    const storedUser =
      await repository.findByEmailForAuth(
        testEmail
      );

    assert.equal(
      await verifyPassword(
        testPassword,
        storedUser.password_hash
      ),
      true
    );

    console.log(
      "TEST 6: Stored password verification - PASS"
    );

    // TEST 7: Duplicate email rejection
    await assert.rejects(
      () => repository.createCustomer(customerData),
      { code: "ER_DUP_ENTRY" }
    );

    console.log(
      "TEST 7: Duplicate email rejected - PASS"
    );

  } finally {
    // Always remove temporary test changes
    try {
      await connection.rollback();
    } catch (error) {
      connection.destroy();
      throw error;
    }

    connection.release();
  }

  // TEST 8: Verify rollback from the pool
  const remainingUser =
    await userRepository.findByEmailForAuth(
      testEmail
    );

  assert.equal(remainingUser, null);

  console.log(
    "TEST 8: Transaction rollback - PASS"
  );

  console.log("--------------------------------");
  console.log("All 8 repository tests passed");
  console.log("--------------------------------");
}

runRepositoryTests()
  .finally(() => closePool())
  .catch((error) => {
    console.error(
      "Repository testing failed:",
      error.message
    );

    process.exitCode = 1;
  });