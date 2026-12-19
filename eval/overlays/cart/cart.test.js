const test = require('node:test');
const assert = require('node:assert');
const { subtotal, total } = require('./cart');

test('subtotal adds price times quantity', () => {
  assert.strictEqual(subtotal([{ price: 450, qty: 2 }, { price: 1200, qty: 1 }]), 2100);
});

test('total without a code adds shipping under 50.00', () => {
  assert.strictEqual(total([{ price: 2000, qty: 1 }]), 2590);
});
