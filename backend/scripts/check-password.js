require("dotenv").config();

const assert = require("node:assert/strict");

const {
  validateNewPassword,
  hashPassword,
  verifyPassword,
} = require("../src/utils/password.utils");

async function runPasswordTests() {
  const testPassword = "FitForge-Test-Password!";

  console.log("--------------------------------");
  console.log("FitForge Password Utility Testing");
  console.log("--------------------------------");

  // TEST 1: Valid password
  assert.equal(
    validateNewPassword(testPassword),
    null
  );

  console.log("TEST 1: Valid password - PASS");

  // TEST 2: Password hashing
  const hash = await hashPassword(testPassword);

  assert.notEqual(hash, testPassword);
  assert.equal(hash.length, 60);

  console.log("TEST 2: Password hashing - PASS");

  // TEST 3: Correct password
  assert.equal(
    await verifyPassword(testPassword, hash),
    true
  );

  console.log("TEST 3: Correct password - PASS");

  // TEST 4: Incorrect password
  assert.equal(
    await verifyPassword("WrongPassword123!", hash),
    false
  );

  console.log("TEST 4: Incorrect password - PASS");

  // TEST 5: Unique salts
  const secondHash = await hashPassword(testPassword);

  assert.notEqual(hash, secondHash);

  console.log("TEST 5: Unique salts - PASS");

  // TEST 6: Short password rejection
  await assert.rejects(
    () => hashPassword("abc123"),
    /at least 15 characters/
  );

  console.log("TEST 6: Short password rejected - PASS");

  // TEST 7: Oversized password rejection
  await assert.rejects(
    () => hashPassword("a".repeat(73)),
    /72 bytes/
  );

  console.log("TEST 7: Oversized password rejected - PASS");

  // TEST 8: UTF-8 byte length validation
  await assert.rejects(
    () => hashPassword("é".repeat(37)),
    /72 bytes/
  );

  console.log("TEST 8: UTF-8 validation - PASS");

  // TEST 9: Invalid hash verification
  assert.equal(
    await verifyPassword(testPassword, "invalid-hash"),
    false
  );

  console.log("TEST 9: Invalid hash rejected - PASS");

  console.log("--------------------------------");
  console.log("All 9 password tests passed");
  console.log("--------------------------------");
}

runPasswordTests().catch((error) => {
  console.error("Password testing failed:", error.message);
  process.exitCode = 1;
});