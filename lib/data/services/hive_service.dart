import 'package:hive_flutter/hive_flutter.dart';
import '../models/password_entry.dart';

class HiveService {
  static const String mainBoxName = 'safevault_main';
  static const String panicBoxName = 'safevault_panic';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(PasswordEntryAdapter());
  }

  Future<Box<PasswordEntry>> openBox(String boxName, List<int> encryptionKey) async {
    if (Hive.isBoxOpen(boxName)) {
      return Hive.box<PasswordEntry>(boxName);
    }
    return await Hive.openBox<PasswordEntry>(
      boxName,
      encryptionCipher: HiveAesCipher(encryptionKey),
    );
  }

  // fermeture propre
  Future<void> closeBox(String boxName) async {
    if(Hive.isBoxOpen(boxName)) {
      await Hive.box(boxName).close();
    }
  }

  Future<void> deleteBox(String boxName) async {
    await Hive.deleteBoxFromDisk(boxName);
  }
}