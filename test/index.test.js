const { test } = require('node:test');
const assert = require('node:assert');
const fs = require('node:fs');

test('index.html contient le canvas du jeu', () => {
  const html = fs.readFileSync('index.html', 'utf8');
  assert.match(html, /<canvas/);
});
