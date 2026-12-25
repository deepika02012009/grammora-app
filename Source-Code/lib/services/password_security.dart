import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

/// Pure-Dart cryptographic helpers for offline password hashing and session tokens.
class PasswordSecurity {
  PasswordSecurity._();

  static const int defaultIterations = 5000;
  static const int _hashBytes = 32;

  /// Generates a cryptographically secure random base64url salt or token.
  static String generateRandomToken({int byteLength = 16}) {
    final random = Random.secure();
    final bytes = Uint8List(byteLength);
    for (var i = 0; i < byteLength; i++) {
      bytes[i] = random.nextInt(256);
    }
    return base64UrlEncode(bytes);
  }

  /// Derives a PBKDF2-HMAC-SHA256 key encoded as base64url.
  static String deriveKey({
    required String password,
    required String salt,
    int iterations = defaultIterations,
  }) {
    final passwordBytes = Uint8List.fromList(utf8.encode(password));
    final saltBytes = Uint8List.fromList(utf8.encode(salt));

    // Single 32-byte block (dkLen == 32 == SHA-256 output length).
    final blockInput = Uint8List(saltBytes.length + 4)
      ..setAll(0, saltBytes)
      ..[saltBytes.length] = 0
      ..[saltBytes.length + 1] = 0
      ..[saltBytes.length + 2] = 0
      ..[saltBytes.length + 3] = 1;

    var u = _hmacSha256(passwordBytes, blockInput);
    final result = Uint8List.fromList(u);

    for (var i = 1; i < iterations; i++) {
      u = _hmacSha256(passwordBytes, u);
      for (var j = 0; j < _hashBytes; j++) {
        result[j] ^= u[j];
      }
    }

    return base64UrlEncode(result);
  }

  /// Verifies a candidate password against stored salt, iterations, and digest.
  static bool verifyPassword({
    required String password,
    required String salt,
    required int iterations,
    required String expectedDigest,
  }) {
    final actualDigest = deriveKey(
      password: password,
      salt: salt,
      iterations: iterations,
    );
    return constantTimeEquals(actualDigest, expectedDigest);
  }

  /// Constant-time string comparison to reduce timing side-channel leaks.
  static bool constantTimeEquals(String a, String b) {
    final aBytes = utf8.encode(a);
    final bBytes = utf8.encode(b);
    if (aBytes.length != bBytes.length) return false;
    var diff = 0;
    for (var i = 0; i < aBytes.length; i++) {
      diff |= aBytes[i] ^ bBytes[i];
    }
    return diff == 0;
  }

  static Uint8List _hmacSha256(Uint8List key, Uint8List message) {
    const blockSize = 64;
    var normalizedKey = key;
    if (normalizedKey.length > blockSize) {
      normalizedKey = _sha256(normalizedKey);
    }

    final paddedKey = Uint8List(blockSize)..setAll(0, normalizedKey);
    final oKeyPad = Uint8List(blockSize);
    final iKeyPad = Uint8List(blockSize);
    for (var i = 0; i < blockSize; i++) {
      oKeyPad[i] = paddedKey[i] ^ 0x5c;
      iKeyPad[i] = paddedKey[i] ^ 0x36;
    }

    final inner = Uint8List(blockSize + message.length)
      ..setAll(0, iKeyPad)
      ..setAll(blockSize, message);
    final innerHash = _sha256(inner);

    final outer = Uint8List(blockSize + innerHash.length)
      ..setAll(0, oKeyPad)
      ..setAll(blockSize, innerHash);
    return _sha256(outer);
  }

  static Uint8List _sha256(Uint8List data) {
    const k = <int>[
      0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1,
      0x923f82a4, 0xab1c5ed5, 0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3,
      0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174, 0xe49b69c1, 0xefbe4786,
      0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
      0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147,
      0x06ca6351, 0x14292967, 0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13,
      0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85, 0xa2bfe8a1, 0xa81a664b,
      0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
      0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a,
      0x5b9cca4f, 0x682e6ff3, 0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208,
      0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
    ];

    var h0 = 0x6a09e667;
    var h1 = 0xbb67ae85;
    var h2 = 0x3c6ef372;
    var h3 = 0xa54ff53a;
    var h4 = 0x510e527f;
    var h5 = 0x9b05688c;
    var h6 = 0x1f83d9ab;
    var h7 = 0x5be0cd19;

    final bitLen = data.length * 8;
    final zeroPadLen = (56 - (data.length + 1) % 64 + 64) % 64;
    final padded = Uint8List(data.length + 1 + zeroPadLen + 8)
      ..setAll(0, data)
      ..[data.length] = 0x80;

    final lenView = ByteData.sublistView(padded, padded.length - 8);
    lenView.setUint32(0, (bitLen >> 32) & 0xffffffff);
    lenView.setUint32(4, bitLen & 0xffffffff);

    final w = List<int>.filled(64, 0);
    final bd = ByteData.sublistView(padded);

    int rotr(int value, int shift) =>
        ((value & 0xffffffff) >>> shift) | ((value << (32 - shift)) & 0xffffffff);

    for (var offset = 0; offset < padded.length; offset += 64) {
      for (var i = 0; i < 16; i++) {
        w[i] = bd.getUint32(offset + i * 4);
      }
      for (var i = 16; i < 64; i++) {
        final s0 = rotr(w[i - 15], 7) ^ rotr(w[i - 15], 18) ^ (w[i - 15] >>> 3);
        final s1 = rotr(w[i - 2], 17) ^ rotr(w[i - 2], 19) ^ (w[i - 2] >>> 10);
        w[i] = (w[i - 16] + s0 + w[i - 7] + s1) & 0xffffffff;
      }

      var a = h0;
      var b = h1;
      var c = h2;
      var d = h3;
      var e = h4;
      var f = h5;
      var g = h6;
      var h = h7;

      for (var i = 0; i < 64; i++) {
        final s1 = rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25);
        final ch = (e & f) ^ ((~e & 0xffffffff) & g);
        final temp1 = (h + s1 + ch + k[i] + w[i]) & 0xffffffff;
        final s0 = rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22);
        final maj = (a & b) ^ (a & c) ^ (b & c);
        final temp2 = (s0 + maj) & 0xffffffff;

        h = g;
        g = f;
        f = e;
        e = (d + temp1) & 0xffffffff;
        d = c;
        c = b;
        b = a;
        a = (temp1 + temp2) & 0xffffffff;
      }

      h0 = (h0 + a) & 0xffffffff;
      h1 = (h1 + b) & 0xffffffff;
      h2 = (h2 + c) & 0xffffffff;
      h3 = (h3 + d) & 0xffffffff;
      h4 = (h4 + e) & 0xffffffff;
      h5 = (h5 + f) & 0xffffffff;
      h6 = (h6 + g) & 0xffffffff;
      h7 = (h7 + h) & 0xffffffff;
    }

    final out = Uint8List(32);
    final outView = ByteData.sublistView(out);
    outView.setUint32(0, h0);
    outView.setUint32(4, h1);
    outView.setUint32(8, h2);
    outView.setUint32(12, h3);
    outView.setUint32(16, h4);
    outView.setUint32(20, h5);
    outView.setUint32(24, h6);
    outView.setUint32(28, h7);
    return out;
  }
}
