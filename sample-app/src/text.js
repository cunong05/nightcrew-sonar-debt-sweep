// Text helpers (sample app with planted quality issues).
/**
 * Convert a string into a URL-friendly slug.
 *
 * Lowercases the input and replaces runs of non-alphanumeric characters
 * with single hyphens, trimming leading and trailing hyphens.
 *
 * @param {*} s - The value to slugify; non-string values yield an empty string.
 * @returns {string} The slugified string, or "" when `s` is not a string.
 */
function slugify(s) {
  if (typeof s !== "string") return "";
  return s.toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-|-$/g, "");
}

/**
 * Truncate a string to at most `n` characters, appending an ellipsis.
 *
 * Strings short enough are returned unchanged; otherwise the result is
 * cut so that, including the "..." suffix, it fits within `n` characters.
 *
 * @param {string} s - The string to truncate.
 * @param {number} n - The maximum allowed length of the result.
 * @returns {string} The possibly truncated string.
 */
function truncate(s, n) {
  if (s.length <= n) return s;
  if (n <= 3) return "...".slice(0, Math.max(n, 0));
  return s.slice(0, n - 3) + "...";
}

/**
 * Count the number of whitespace-separated words in a string.
 *
 * @param {string} s - The string whose words are counted.
 * @returns {number} The word count; 0 for empty or whitespace-only input.
 */
function countWords(s) {
  const parts = s.trim().split(/\s+/);
  if (parts[0] === "") return 0;
  return parts.length;
}

module.exports = { slugify, truncate, countWords };
