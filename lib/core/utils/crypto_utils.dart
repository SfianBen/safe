import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';

// utilitaires pour le hachage et la génération de clés
class CryptoUtils {
  // génère une clé aes 256 bits (32 bytes) pour hive
  static List<int> generateHiveKey() {
    final secureRandom = Random.secure();
    return List<int>.generate(32, (i) => secureRandom.nextInt(256));
  }

  // hachage du pin avec sha-256 (suffisant pour ce contexte local)
  // note: en prod critique, préférer argon2 ou pbkdf2
  static String hashPin(String pin, String salt) {
    final bytes = utf8.encode(pin + salt);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
}