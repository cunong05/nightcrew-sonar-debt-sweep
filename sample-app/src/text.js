// Text helpers (sample app with planted quality issues).
function slugify(s) {
  return s.toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-|-$/g, "");
}

function truncate(s, n) {
  if (s.length <= n) return s;
  return s.slice(0, n - 3) + "...";
}

function countWords(s) {
  var parts = s.trim().split(/\s+/);
  if (parts[0] == "") return 0;
  return parts.length;
}

module.exports = { slugify, truncate, countWords };
