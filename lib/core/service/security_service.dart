import 'dart:convert';
import 'package:crypto/crypto.dart';

class SecurityService {
  String hashPassword(String password) {
    var bytes = utf8.encode(password); // Ubah string ke bytes
    var digest = sha256.convert(bytes); // Proses hashing
    return digest.toString();
  }

  // Fungsi untuk memverifikasi password
  bool verifyPassword(String password, String hashedPassword) {
    return hashPassword(password) == hashedPassword;
  }

  // Fungsi untuk generate Random Token (untuk session user)
  String generateRandomToken() {
    var randomValue = DateTime.now().millisecondsSinceEpoch.toString();
    var bytes = utf8.encode(randomValue);
    return sha256.convert(bytes).toString();
  }
}