const mysql = require("mysql2/promise");

// Verify required environment variables
const requiredVariables = [
  "DB_HOST",
  "DB_PORT",
  "DB_USER",
  "DB_PASSWORD",
  "DB_NAME",
];

for (const variable of requiredVariables) {
  if (!process.env[variable]) {
    throw new Error(
      `Missing environment variable: ${variable}`
    );
  }
}

// Create database connection pool
const pool = mysql.createPool({
  host: process.env.DB_HOST,
  port: Number(process.env.DB_PORT),
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,

  waitForConnections: true,
  connectionLimit: Number(
    process.env.DB_POOL_LIMIT || 10
  ),
  queueLimit: 50,

  charset: "utf8mb4",
  timezone: "Z",
  dateStrings: true,
});

// Get a configured database connection
async function getConnection() {
  const connection = await pool.getConnection();

  try {
    // Use UTC for database operations
    await connection.query(
      "SET SESSION time_zone = '+00:00'"
    );

    // Enable strict SQL mode
    await connection.query(`
      SET SESSION sql_mode = CASE
        WHEN FIND_IN_SET(
          'STRICT_TRANS_TABLES',
          @@SESSION.sql_mode
        ) > 0
        THEN @@SESSION.sql_mode
        ELSE CONCAT_WS(
          ',',
          NULLIF(@@SESSION.sql_mode, ''),
          'STRICT_TRANS_TABLES'
        )
      END
    `);

    return connection;
  } catch (error) {
    connection.destroy();
    throw error;
  }
}

// Execute a database query
async function query(sql, params = []) {
  const connection = await getConnection();

  try {
    const [result] = await connection.execute(
      sql,
      params
    );

    return result;
  } finally {
    connection.release();
  }
}

// Close all database connections
async function closePool() {
  await pool.end();
}

module.exports = {
  getConnection,
  query,
  closePool,
};