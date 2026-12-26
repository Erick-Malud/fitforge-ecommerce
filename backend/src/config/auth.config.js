const secret = process.env.JWT_SECRET;
const issuer = process.env.JWT_ISSUER;
const audience = process.env.JWT_AUDIENCE;

const expiresIn =
  process.env.JWT_EXPIRES_IN || "1h";

// Validate JWT secret
if (
  !secret ||
  !/^[0-9a-f]{64}$/i.test(secret)
) {
  throw new Error("Invalid JWT secret configuration");
}

// Validate issuer and audience
if (!issuer || !audience) {
  throw new Error("Missing JWT issuer or audience");
}

// Validate token expiration
const duration = /^([1-9]\d*)(s|m|h)$/.exec(expiresIn);

if (!duration) {
  throw new Error("Invalid JWT expiration configuration");
}

const timeUnits = {
  s: 1,
  m: 60,
  h: 3600,
};

const expiresInSeconds =
  Number(duration[1]) * timeUnits[duration[2]];

if (
  !Number.isSafeInteger(expiresInSeconds) ||
  expiresInSeconds > 3600
) {
  throw new Error("JWT expiration must not exceed 1 hour");
}

module.exports = {
  JWT_KEY: Buffer.from(secret, "hex"),
  JWT_ISSUER: issuer,
  JWT_AUDIENCE: audience,
  JWT_EXPIRES_IN: expiresInSeconds,
  JWT_ALGORITHM: "HS256",
};