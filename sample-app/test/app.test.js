const test = require("node:test");
const assert = require("node:assert");
const cart = require("../src/cart");
const users = require("../src/users");
const text = require("../src/text");

test("cart total with tax", () => {
  const c = [];
  cart.addItem(c, { name: "a", price: 10000, qty: 2 });
  assert.strictEqual(cart.total(c), 22200);
  assert.strictEqual(cart.formatTotal(c), "Rp22200.00");
});

test("users", () => {
  assert.strictEqual(users.findUser([{ id: 1 }], 1).id, 1);
  assert.strictEqual(users.findUser([], 9), null);
  assert.strictEqual(users.greet({ name: " Budi " }), "Halo, Budi");
  assert.strictEqual(users.isAdult({ age: 20 }), true);
  assert.strictEqual(users.isAdult({ age: 10 }), false);
});

test("text", () => {
  assert.strictEqual(text.slugify("Halo Dunia!"), "halo-dunia");
  assert.strictEqual(text.truncate("abcdef", 5), "ab...");
  assert.strictEqual(text.countWords("satu dua tiga"), 3);
  assert.strictEqual(text.countWords(""), 0);
});
