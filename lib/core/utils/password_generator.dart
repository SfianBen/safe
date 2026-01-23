import 'dart:math';

// logique de génération de mot de passe
class PasswordGenerator {
  static String generate({
    required int length,
    required bool useUpper,
    required bool useLower,
    required bool useNumbers,
    required bool useSymbols,
  }) {
    const lower = 'abcdefghijklmnopqrstuvwxyz';
    const upper = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    const numbers = '0123456789';
    const symbols = '!@#\$%^&*()_+-=[]{}|;:,.<>?';

    String chars = '';
    if (useLower) chars += lower;
    if (useUpper) chars += upper;
    if (useNumbers) chars += numbers;
    if (useSymbols) chars += symbols;

    if (chars.isEmpty) return '';

    final random = Random.secure();
    return List.generate(length, (index) => chars[random.nextInt(chars.length)])
        .join();
  }

  // estimation simple de la force (0.0 à 1.0)
  static double calculateStrength(String password) {
    if (password.isEmpty) return 0.0;
    double score = 0;
    if (password.length > 8) score += 0.2;
    if (password.length > 12) score += 0.2;
    if (password.contains(RegExp(r'[A-Z]'))) score += 0.15;
    if (password.contains(RegExp(r'[a-z]'))) score += 0.15;
    if (password.contains(RegExp(r'[0-9]'))) score += 0.15;
    if (password.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>]'))) score += 0.15;
    return score > 1.0 ? 1.0 : score;
  }
}