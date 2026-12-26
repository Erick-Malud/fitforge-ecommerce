const { query } = require("../config/database");

// Public user fields
const USER_FIELDS = `
  id,
  first_name,
  last_name,
  email,
  phone,
  role,
  status,
  created_at,
  updated_at
`;

function createUserRepository(execute = query) {

  // Find user by email for authentication
  async function findByEmailForAuth(email) {
    const rows = await execute(
      `
        SELECT
          ${USER_FIELDS},
          password_hash
        FROM users
        WHERE email = ?
        LIMIT 1
      `,
      [email]
    );

    return rows[0] || null;
  }

  // Find user by ID without password hash
  async function findById(userId) {
    const rows = await execute(
      `
        SELECT ${USER_FIELDS}
        FROM users
        WHERE id = ?
        LIMIT 1
      `,
      [userId]
    );

    return rows[0] || null;
  }

  // Register a new customer
  async function createCustomer({
    firstName,
    lastName,
    email,
    passwordHash,
    phone = null,
  }) {
    const result = await execute(
      `
        INSERT INTO users (
          first_name,
          last_name,
          email,
          password_hash,
          phone,
          role,
          status
        )
        VALUES (?, ?, ?, ?, ?, 'customer', 'active')
      `,
      [
        firstName,
        lastName,
        email,
        passwordHash,
        phone,
      ]
    );

    return findById(result.insertId);
  }

  return {
    findByEmailForAuth,
    findById,
    createCustomer,
  };
}

module.exports = {
  ...createUserRepository(),
  createUserRepository,
};