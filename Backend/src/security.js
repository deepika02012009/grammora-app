const crypto = require('node:crypto');

const DEFAULT_ITERATIONS = 100000;
const KEY_LENGTH = 32;

/**
 * Generates a cryptographically secure random base64url token or salt.
 */
function generateToken(byteLength = 32) {
  return crypto.randomBytes(byteLength).toString('base64url');
}

/**
 * Derives a PBKDF2-HMAC-SHA256 digest encoded as base64url.
 */
function hashPassword(password, salt, iterations = DEFAULT_ITERATIONS) {
  return crypto
    .pbkdf2Sync(String(password), String(salt), iterations, KEY_LENGTH, 'sha256')
    .toString('base64url');
}

/**
 * Constant-time password verification against stored salt, iterations, and hash.
 */
function verifyPassword(password, salt, iterations, expectedHash) {
  const actual = Buffer.from(hashPassword(password, salt, iterations), 'utf8');
  const expected = Buffer.from(String(expectedHash), 'utf8');
  if (actual.length !== expected.length) return false;
  return crypto.timingSafeEqual(actual, expected);
}

function isValidEmail(email) {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(String(email || '').trim());
}

module.exports = {
  DEFAULT_ITERATIONS,
  generateToken,
  hashPassword,
  verifyPassword,
  isValidEmail,
};
