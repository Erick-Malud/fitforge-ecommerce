require("dotenv").config();

const readline = require("node:readline");
const { Writable } = require("node:stream");

const app = require("../src/app");

const {
  query,
  closePool,
} = require("../src/config/database");

const {
  validateNewPassword,
  hashPassword,
  verifyPassword,
} = require("../src/utils/password.utils");

const {
  verifyAccessToken,
} = require("../src/utils/jwt.utils");

// Read password without displaying it
function readPassword(label) {
  if (
    !process.stdin.isTTY ||
    !process.stdout.isTTY
  ) {
    throw new Error(
      "Run this command in an interactive terminal"
    );
  }

  return new Promise((resolve, reject) => {
    const hiddenOutput = new Writable({
      write(chunk, encoding, callback) {
        callback();
      },
    });

    const rl = readline.createInterface({
      input: process.stdin,
      output: hiddenOutput,
      terminal: true,
      historySize: 0,
    });

    let completed = false;

    process.stdout.write(label);

    rl.once("SIGINT", () => {
      rl.close();
    });

    rl.once("close", () => {
      if (!completed) {
        completed = true;
        process.stdout.write("\n");

        reject(
          new Error("Password entry cancelled")
        );
      }
    });

    rl.question("", (answer) => {
      if (completed) {
        return;
      }

      completed = true;
      rl.close();

      process.stdout.write("\n");

      resolve(answer);
    });
  });
}

// Verify admin through the real HTTP API
async function verifyAdminAccess(admin, password) {
  let server;

  try {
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

    // Verify login
    const loginResponse = await fetch(
      `${baseUrl}/api/auth/login`,
      {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          email: admin.email,
          password,
        }),
      }
    );

    if (loginResponse.status !== 200) {
      throw new Error(
        `Admin login failed: HTTP ${loginResponse.status}`
      );
    }

    const loginBody = await loginResponse.json();

    const { user, accessToken } = loginBody.data;

    if (
      user.id !== admin.id ||
      user.role !== "admin" ||
      user.status !== "active"
    ) {
      throw new Error("Invalid admin account information");
    }

    console.log("CHECK: Admin login - PASS");

    // Verify access token
    const tokenData = verifyAccessToken(accessToken);

    if (tokenData.userId !== admin.id) {
      throw new Error("Invalid admin access token");
    }

    console.log("CHECK: Admin access token - PASS");

    // Verify authenticated account
    const meResponse = await fetch(
      `${baseUrl}/api/auth/me`,
      {
        headers: {
          Authorization: `Bearer ${accessToken}`,
        },
      }
    );

    if (meResponse.status !== 200) {
      throw new Error("Authenticated account check failed");
    }

    const meBody = await meResponse.json();

    if (
      meBody.data.user.id !== admin.id ||
      meBody.data.user.role !== "admin" ||
      meBody.data.user.status !== "active"
    ) {
      throw new Error("Admin identity verification failed");
    }

    console.log("CHECK: Admin identity - PASS");

    // Verify admin-only access
    const adminResponse = await fetch(
      `${baseUrl}/api/auth/admin-check`,
      {
        headers: {
          Authorization: `Bearer ${accessToken}`,
        },
      }
    );

    if (adminResponse.status !== 200) {
      throw new Error("Admin authorization failed");
    }

    const adminBody = await adminResponse.json();

    if (
      adminBody.data.role !== "admin" ||
      adminBody.data.userId !== admin.id
    ) {
      throw new Error("Admin role verification failed");
    }

    console.log("CHECK: Admin authorization - PASS");

    // Verify sensitive information is excluded
    if (
      Object.hasOwn(user, "password_hash") ||
      Object.hasOwn(user, "password") ||
      Object.hasOwn(meBody.data.user, "password_hash") ||
      Object.hasOwn(meBody.data.user, "password")
    ) {
      throw new Error("Sensitive data exposed");
    }

    console.log("CHECK: Sensitive data protected - PASS");

  } finally {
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
  }
}

async function run() {
  const mode = process.argv[2];

  if (!["setup", "check"].includes(mode)) {
    throw new Error("Invalid admin account command");
  }

  // Restrict this script to the local development database
  if (
    process.env.NODE_ENV !== "development" ||
    process.env.DB_HOST !== "127.0.0.1" ||
    process.env.DB_NAME !== "fitforge_db"
  ) {
    throw new Error(
      "Admin setup is restricted to local development"
    );
  }

  console.log("--------------------------------");
  console.log("FitForge Admin Account Management");
  console.log("--------------------------------");

  // Locate the existing admin account
  const admins = await query(`
    SELECT
      id,
      first_name,
      last_name,
      email,
      role,
      status
    FROM users
    WHERE role = 'admin'
    LIMIT 2
  `);

  if (admins.length !== 1) {
    throw new Error(
      "Expected exactly one existing admin account"
    );
  }

  const admin = admins[0];

  console.table([admin]);

  let password;

  if (mode === "setup") {
    // Prevent accidental password replacement
    if (admin.status !== "inactive") {
      throw new Error(
        "Admin is already active. Use the admin-check command"
      );
    }

    password = await readPassword(
      "Enter new admin password: "
    );

    const passwordError = validateNewPassword(password);

    if (passwordError) {
      throw new Error(passwordError);
    }

    const confirmation = await readPassword(
      "Confirm new admin password: "
    );

    if (password !== confirmation) {
      throw new Error("Passwords do not match");
    }

    // Hash password
    const passwordHash = await hashPassword(password);

    if (
      !(await verifyPassword(password, passwordHash))
    ) {
      throw new Error("Password hash verification failed");
    }

    console.log("CHECK: Password hashing - PASS");

    // Activate only the existing inactive admin
    const result = await query(
      `
        UPDATE users
        SET
          password_hash = ?,
          status = 'active'
        WHERE id = ?
          AND email = ?
          AND role = 'admin'
          AND status = 'inactive'
      `,
      [
        passwordHash,
        admin.id,
        admin.email,
      ]
    );

    if (result.affectedRows !== 1) {
      throw new Error("Admin account activation failed");
    }

    console.log("CHECK: Admin account activation - PASS");
    console.log("Admin account is now active.");

  } else {
    if (admin.status !== "active") {
      throw new Error(
        "Admin is inactive. Run admin setup first"
      );
    }

    password = await readPassword(
      "Enter admin password: "
    );
  }

  await verifyAdminAccess(admin, password);

  console.log("--------------------------------");
  console.log("Admin account verification successful");
  console.log("--------------------------------");
}

run()
  .finally(() => closePool())
  .catch((error) => {
    console.error(
      "Admin account operation failed:",
      error.message
    );

    process.exitCode = 1;
  });