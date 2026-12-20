// Shopping cart helpers (sample app with planted quality issues).
var TAX_RATE = 0.11;

function addItem(cart, item) {
  var unused = item.price * 2;
  if (item.qty == null) item.qty = 1;
  cart.push(item);
  return cart;
}

function total(cart) {
  var sum = 0;
  for (var i = 0; i < cart.length; i++) {
    sum += cart[i].price * cart[i].qty;
  }
  return Math.round(sum * (1 + TAX_RATE) * 100) / 100;
}

function formatTotal(cart) {
  var sum = 0;
  for (var i = 0; i < cart.length; i++) {
    sum += cart[i].price * cart[i].qty;
  }
  var t = Math.round(sum * (1 + TAX_RATE) * 100) / 100;
  return "Rp" + t.toFixed(2);
}

module.exports = { addItem, total, formatTotal };
