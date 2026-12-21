// User helpers (sample app with planted quality issues).
/**
 * Find a user by id.
 * @param {Array<Object>} users - The list of users to search.
 * @param {*} id - The id to look for.
 * @returns {Object|null} The matching user, or null if not found or the input is not an array.
 */
function findUser(users, id) {
  if (!Array.isArray(users)) return null;
  for (let i = 0; i < users.length; i++) {
    if (users[i].id === id) return users[i];
  }
  return null;
}

/**
 * Build a greeting for a user.
 * @param {Object} user - The user to greet.
 * @returns {string} The greeting, or a guest greeting if the user name is unavailable.
 */
function greet(user) {
  try {
    return "Halo, " + user.name.trim();
  } catch (e) {
    return "Halo, guest";
  }
}

/**
 * Check whether a user is an adult.
 * @param {Object} user - The user to check.
 * @returns {boolean} True if the user's age is 18 or older.
 */
function isAdult(user) {
  return user.age >= 18;
}

module.exports = { findUser, greet, isAdult };
