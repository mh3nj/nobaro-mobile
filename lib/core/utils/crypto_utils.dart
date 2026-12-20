import 'dart:convert';

class CryptoUtils {
  CryptoUtils._();

  /// djb2 32-bit unsigned hash matching desktop core/utils.ts.
  static int hashPassword(String password) {
    int h = 5381;
    for (int i = 0; i < password.length; i++) {
      h = ((h << 5) + h + password.codeUnitAt(i)) & 0xFFFFFFFF;
    }
    return h;
  }

  /// Lossless UTF-8 byte-level XOR cipher, returned as lowercase hex.
  static String xorCipher(String text, String password) {
    final data = utf8.encode(text);
    if (password.isEmpty) {
      return data.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    }
    final key = utf8.encode(password);
    final out = List<int>.filled(data.length, 0);
    for (int i = 0; i < data.length; i++) {
      out[i] = data[i] ^ key[i % key.length];
    }
    return out.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  /// Inverse of [xorCipher]. Returns '' for malformed hex.
  static String xorDecipher(String hexStr, String password) {
    try {
      final clean = hexStr.trim().replaceAll(RegExp(r'\s+'), '');
      if (clean.length.isOdd) return '';
      final bytes = <int>[];
      for (int i = 0; i < clean.length; i += 2) {
        final chunk = clean.substring(i, i + 2);
        final v = int.tryParse(chunk, radix: 16);
        if (v == null) return '';
        bytes.add(v);
      }
      if (password.isEmpty) return utf8.decode(bytes, allowMalformed: true);
      final key = utf8.encode(password);
      final out = List<int>.filled(bytes.length, 0);
      for (int i = 0; i < bytes.length; i++) {
        out[i] = bytes[i] ^ key[i % key.length];
      }
      return utf8.decode(out, allowMalformed: true);
    } catch (_) {
      return '';
    }
  }

  /// Validates a NOBARO_ENCRYPTED_V1 bundle against a password.
  /// Returns a record with either [text] or [error].
  static ({String? text, String? error}) decryptLne(String bundle, String password) {
    final parts = bundle.split('\n');
    if (parts.isEmpty || parts[0].trim() != 'NOBARO_ENCRYPTED_V1') {
      return (text: null, error: 'Invalid .lne file format.');
    }
    final storedHash = int.tryParse(parts.length > 1 ? parts[1].trim() : '');
    if (storedHash != hashPassword(password)) {
      return (text: null, error: 'Wrong decryption password.');
    }
    final cipherHex = parts.skip(2).join('\n');
    final plain = xorDecipher(cipherHex, password);
    return (text: plain.replaceAll(r'\n', '\n'), error: null);
  }
}
