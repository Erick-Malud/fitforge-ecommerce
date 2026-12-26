const userRepository = require(
    "../repositories/user.repository"
  );

  const AppError = require("../utils/app-error");

  const {
    hashPassword,
    verifyPassword,
  } = require("../utils/password.utils");

  const {
    generateAccessToken,
  } = require("../utils/jwt.utils");

  const {
    validateRegistration,
    validateLogin,
  } = require("../validators/auth.validator");

  function toPublicUser(user) {
    return {
      id: user.id,
      first_name: user.first_name,
      last_name: user.last_name,
      email: user.email,
      phone: user.phone,
      role: user.role,
      status: user.status,
      created_at: user.created_at,
      updated_at: user.updated_at,
    };
  }

  // Dummy password comparison for unknown accounts
  let dummyHashPromise;

  function getDummyHash() {
    if (!dummyHashPromise) {
      dummyHashPromise = hashPassword(
        "FitForge-Dummy-Comparison-Only!"
      );
    }

    return dummyHashPromise;
  }

  function createAuthService(repository = userRepository) {

    // Register a new customer
    async function registerCustomer(input) {
      const data = validateRegistration(input);

      const passwordHash = await hashPassword(
        data.password
      );

      let user;

      try {
        user = await repository.createCustomer({
          firstName: data.firstName,
          lastName: data.lastName,
          email: data.email,
          passwordHash,
          phone: data.phone,
        });
      } catch (error) {
        if (error.code === "ER_DUP_ENTRY") {
          throw new AppError(
            409,
            "Email address is already registered"
          );
        }

        throw error;
      }

      const accessToken = generateAccessToken(user.id);

      return {
        user: toPublicUser(user),
        accessToken,
      };
    }

    // Authenticate an existing user
    async function login(input) {
      const { email, password } = validateLogin(input);

      const user = await repository.findByEmailForAuth(
        email
      );

      const dummyHash = await getDummyHash();

      const passwordHash = user?.password_hash || dummyHash;

      const passwordValid = await verifyPassword(
        password,
        passwordHash
      );

      if (
        !user ||
        !passwordValid ||
        user.status !== "active"
      ) {
        throw new AppError(
          401,
          "Invalid email or password"
        );
      }

      const accessToken = generateAccessToken(user.id);

      return {
        user: toPublicUser(user),
        accessToken,
      };
    }

    return {
      registerCustomer,
      login,
    };
  }

  module.exports = {
    ...createAuthService(),
    createAuthService,
  };
