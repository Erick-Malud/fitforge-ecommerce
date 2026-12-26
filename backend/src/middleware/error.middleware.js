const AppError = require("../utils/app-error");

// Handle unknown routes
function notFound(req, res) {
  res.status(404).json({
    success: false,
    message: "Route not found",
    path: req.path,
  });
}

// Global error handler
function errorHandler(err, req, res, next) {
  if (res.headersSent) {
    return next(err);
  }

  const candidateStatus =
    err.statusCode || err.status;

  const statusCode =
    Number.isInteger(candidateStatus) &&
    candidateStatus >= 400 &&
    candidateStatus < 600
      ? candidateStatus
      : 500;

  let message;

  if (statusCode >= 500) {
    message = "Internal server error";

    console.error(
      "Request failed:",
      err.code || err.name || "UnknownError"
    );
  } else if (err instanceof AppError) {
    message = err.message;
  } else if (statusCode === 400) {
    message = "Invalid request";
  } else if (statusCode === 413) {
    message = "Request body is too large";
  } else {
    message = "Request failed";
  }

  res.status(statusCode).json({
    success: false,
    message,
  });
}

module.exports = {
  notFound,
  errorHandler,
};