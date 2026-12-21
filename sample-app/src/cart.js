// Shopping cart helpers (sample app with planted quality issues).
var TAX_RATE = 0.11;

/**
 * Adds an item to the shopping cart.
 * Defaults the item quantity to 1 when it is null.
 *
 * @param {Array<Object>} cart - The cart to add the item to.
 * @param {Object} item - The item to add.
 * @param {number} item.price - The unit price; must not be negative.
 * @param {number|null} item.qty - The quantity; null becomes 1.
 * @returns {Array<Object>} The updated cart.
 * @throws {Error} If the item price is negative.
 */
function addItem(cart, item) {
  if (item.qty === null) item.qty = 1;
  if (item.price < 0) throw new Error("price must not be negative");
  cart.push(item);
  return cart;
}

function roundTax(amount) {
  return Math.round(amount * (1 + TAX_RATE) * 100) / 100;
}

/**
 * Computes the tax-inclusive total of a cart.
 *
 * @param {Array<Object>} cart - The cart to total.
 * @returns {number} The total price including tax, rounded to two decimals.
 */
function total(cart) {
  var sum = 0;
  for (var i = 0; i < cart.length; i++) {
    sum += cart[i].price * cart[i].qty;
  }
  return roundTax(sum);
}

/**
 * Formats the cart total as a Rupiah string.
 *
 * @param {Array<Object>} cart - The cart whose total is formatted.
 * @returns {string} The total prefixed with "Rp" and two decimal places.
 */
function formatTotal(cart) {
  var t = total(cart);
  return "Rp" + t.toFixed(2);
}

module.exports = { addItem, total, formatTotal };
