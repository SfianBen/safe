import 'package:hive/hive.dart';
import '../models/password_entry.dart';
import '../services/hive_service.dart';

class VaultRepository {
  final HiveService _hiveService;
  Box<PasswordEntry>? _box;

  VaultRepository(this._hiveService);

  // ouverture dynamique selon le mode (normal ou panique)
  Future<void> initialize(String boxName, List<int> key) async {
    _box = await _hiveService.openBox(boxName, key);
    // nettoyage automatique des entrées temporaires expirées
    _cleanExpiredEntries();
  }

  void _cleanExpiredEntries() {
    if (_box == null) return;
    final now = DateTime.now();
    final expiredKeys = <dynamic>[];

    for (var entry in _box!.values) {
      if (entry.expiryDate != null && now.isAfter(entry.expiryDate!)) {
        expiredKeys.add(entry.key);
      }
    }
    _box!.deleteAll(expiredKeys);
  }

  List<PasswordEntry> getAll() {
    if (_box == null) return [];
    return _box!.values.toList();
  }

  Future<void> addEntry(PasswordEntry entry) async {
    await _box?.add(entry);
  }

  Future<void> updateEntry(PasswordEntry entry) async {
    await entry.save();
  }

  Future<void> deleteEntry(dynamic key) async {
    await _box?.delete(key);
  }

  Future<void> close() async {
    await _box?.close();
    _box = null;
  }
}