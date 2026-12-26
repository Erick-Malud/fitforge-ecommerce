require("dotenv").config();

const app = require("./src/app");

const PORT = process.env.PORT || 5000;
const HOST = "127.0.0.1";

// Start server
app.listen(PORT, HOST, () => {
  console.log("--------------------------------");
  console.log("FitForge Backend Server");
  console.log(`Server running on port ${PORT}`);
  console.log(`API: http://${HOST}:${PORT}`);
  console.log("--------------------------------");
});