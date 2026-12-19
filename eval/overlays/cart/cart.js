// Cart for the bakery's order page. Prices in cents.
const DISCOUNTS = { BAKE10: 0.1, FRIEND20: 0.2 };

function subtotal(items) {
  return items.reduce((sum, item) => sum + item.price * item.qty, 0);
}

function applyDiscount(amount, code) {
  const rate = DISCOUNTS[code] || 0;
  return Math.round(amount * (1 - rate));
}

function lineTotal(item, code) {
  return applyDiscount(item.price * item.qty, code);
}

function total(items, code) {
  const lines = items.reduce((sum, item) => sum + lineTotal(item, code), 0);
  const shipping = lines >= 5000 ? 0 : 590;
  return applyDiscount(lines, code) + shipping;
}

module.exports = { subtotal, applyDiscount, lineTotal, total, DISCOUNTS };
