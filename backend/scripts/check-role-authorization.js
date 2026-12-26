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
  createCustomer,
  findByEmailForAuth,
} = require("../src/repositories/user.repository");

const {
  hashPassword,
} = require("../src/utils/password.utils");

const {
  requireRoles,
} = require("../src/middleware/role.middleware");

async function runTests() {
  console.log("--------------------------------");
  console.log("FitForge Role Authorization Testing");
  console.log("--------------------------------");

  const customerEmail =
    `rbac-customer-${randomUUID()}@example.com`;

  const adminEmail =
    `rbac-admin-${randomUUID()}@example.com`;

  const testPassword =
    randomBytes(24).toString("hex");

  let server;
  let cleanupAllowed = false;

  try {
    // Verify temporary identities are unused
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
      firstName: "RBAC",
      lastName: "Customer",
      email: customerEmail,
      passwordHash: await hashPassword(testPassword),
      phone: null,
    });

    // Create temporary admin
    const admin = await createCustomer({
      firstName: "RBAC",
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

    // Obtain access tokens
    async function login(email) {
      const response = await fetch(
        `${baseUrl}/api/auth/login`,
        {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            email,
            password: testPassword,
          }),
        }
      );

      assert.equal(response.status, 200);

      const body = await response.json();

      return body.data.accessToken;
    }

    const customerToken = await login(customerEmail);
    const adminToken = await login(adminEmail);

    // Protected request helper
    async function get(
      path,
      token,
      extraHeaders = {}
    ) {
      const headers = {
        ...extraHeaders,
      };

      if (token !== undefined) {
        headers.Authorization = `Bearer ${token}`;
      }

      const response = await fetch(
        `${baseUrl}${path}`,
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

    const adminPath = "/api/auth/admin-check";

    // TEST 1: Admin access
    const adminAccess = await get(
      adminPath,
      adminToken
    );

    assert.equal(adminAccess.status, 200);
    assert.equal(adminAccess.body.success, true);
    assert.equal(adminAccess.body.data.role, "admin");

    assert.equal(
      adminAccess.body.data.userId,
      admin.id
    );

    console.log("TEST 1: Admin access granted - PASS");

    // TEST 2: Customer access rejected
    const customerAccess = await get(
      adminPath,
      customerToken
    );

    assert.equal(customerAccess.status, 403);
    assert.equal(customerAccess.body.success, false);

    assert.equal(
      customerAccess.body.message,
      "Access denied. Insufficient permissions"
    );

    console.log("TEST 2: Customer access rejected - PASS");

    // TEST 3: Missing token
    const missingToken = await get(adminPath);

    assert.equal(missingToken.status, 401);

    console.log("TEST 3: Missing token rejected - PASS");

    // TEST 4: Invalid token
    const invalidToken = await get(
      adminPath,
      "invalid-token"
    );

    assert.equal(invalidToken.status, 401);

    console.log("TEST 4: Invalid token rejected - PASS");

    // TEST 5: Client-supplied role ignored
    const spoofedRole = await get(
      `${adminPath}?role=admin`,
      customerToken,
      {
        "X-Role": "admin",
      }
    );

    assert.equal(spoofedRole.status, 403);

    console.log("TEST 5: Role spoofing rejected - PASS");

    // TEST 6: Shared authenticated endpoint
    const customerMe = await get(
      "/api/auth/me",
      customerToken
    );

    const adminMe = await get(
      "/api/auth/me",
      adminToken
    );

    assert.equal(customerMe.status, 200);
    assert.equal(adminMe.status, 200);

    assert.equal(
      customerMe.body.data.user.id,
      customer.id
    );

    assert.equal(
      adminMe.body.data.user.id,
      admin.id
    );

    console.log("TEST 6: Shared authenticated access - PASS");

    // TEST 7: Admin role removed after token issuance
    await query(
      "UPDATE users SET role = 'customer' WHERE id = ? AND email = ?",
      [admin.id, adminEmail]
    );

    const demotedAdmin = await get(
      adminPath,
      adminToken
    );

    assert.equal(demotedAdmin.status, 403);

    console.log("TEST 7: Role change enforced - PASS");

    // TEST 8: Inactive admin
    await query(
      "UPDATE users SET role = 'admin', status = 'inactive' WHERE id = ? AND email = ?",
      [admin.id, adminEmail]
    );

    const inactiveAdmin = await get(
      adminPath,
      adminToken
    );

    assert.equal(inactiveAdmin.status, 401);

    console.log("TEST 8: Inactive admin rejected - PASS");

    // TEST 9: Deleted admin
    await query(
      "DELETE FROM users WHERE id = ? AND email = ?",
      [admin.id, adminEmail]
    );

    const deletedAdmin = await get(
      adminPath,
      adminToken
    );

    assert.equal(deletedAdmin.status, 401);

    console.log("TEST 9: Deleted admin rejected - PASS");

    // TEST 10: Safe response
    assert.equal(
      Object.hasOwn(
        adminAccess.body.data,
        "password_hash"
      ),
      false
    );

    assert.equal(
      adminAccess.headers.get("cache-control"),
      "no-store"
    );

    console.log("TEST 10: Safe response - PASS");

    // TEST 11: Invalid role configuration
    assert.throws(
      () => requireRoles(),
      /Invalid role authorization configuration/
    );

    assert.throws(
      () => requireRoles("superadmin"),
      /Invalid role authorization configuration/
    );

    console.log("TEST 11: Invalid role configuration rejected - PASS");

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
          "DELETE FROM users WHERE email IN (?, ?)",
          [customerEmail, adminEmail]
        );
      }
    }
  }

  // TEST 12: Cleanup verification
  assert.equal(
    await findByEmailForAuth(customerEmail),
    null
  );

  assert.equal(
    await findByEmailForAuth(adminEmail),
    null
  );

  console.log("TEST 12: Test account cleanup - PASS");

  console.log("--------------------------------");
  console.log("All 12 role authorization tests passed");
  console.log("--------------------------------");
}

runTests()
  .finally(() => closePool())
  .catch((error) => {
    console.error(
      "Role authorization testing failed:",
      error.message
    );

    process.exitCode = 1;
  });