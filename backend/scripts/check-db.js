require("dotenv").config();

const {
  query,
  closePool,
} = require("../src/config/database");

async function testDatabaseConnection() {
  try {
    console.log("--------------------------------");
    console.log("FitForge Database Connection Test");
    console.log("--------------------------------");

    const connectionInfo = await query(`
      SELECT
        DATABASE() AS database_name,
        CURRENT_USER() AS database_user,
        VERSION() AS database_version,
        @@SESSION.time_zone AS session_timezone,
        @@SESSION.sql_mode AS sql_mode
    `);

    console.table(connectionInfo);

    const records = await query(`
      SELECT
        (SELECT COUNT(*) FROM users)
          AS total_users,

        (SELECT COUNT(*) FROM products)
          AS total_products,

        (SELECT COUNT(*) FROM exercises)
          AS total_exercises,

        (SELECT COUNT(*) FROM orders)
          AS total_orders,

        (SELECT COUNT(*) FROM inventory_transactions)
          AS total_inventory
    `);

    console.table(records);

    console.log("--------------------------------");
    console.log("Database connection successful");
    console.log("--------------------------------");
  } catch (error) {
    console.error("Database connection failed");
    console.error("Error:", error.message);

    process.exitCode = 1;
  } finally {
    await closePool();
  }
}

testDatabaseConnection();