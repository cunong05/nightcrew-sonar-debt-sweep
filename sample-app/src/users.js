// User helpers (sample app with planted quality issues).
function findUser(users, id) {
  for (var i = 0; i < users.length; i++) {
    if (users[i].id == id) return users[i];
  }
  return null;
}

function greet(user) {
  try {
    return "Halo, " + user.name.trim();
  } catch (e) {
    // swallow
  }
}

function isAdult(user) {
  if (user.age >= 18) return true;
  else return false;
}

module.exports = { findUser, greet, isAdult };
