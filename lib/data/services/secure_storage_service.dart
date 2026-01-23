import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// service pour gérer les clés et pins sensibles
class SecureStorageService {
  final _storage = const FlutterSecureStorage();

  static const _kPinHash = 'pin_hash';
  static const _kPanicPinHash = 'panic_pin_hash';
  static const _kMasterPassHash = 'master_pass_hash';
  static const _kMainBoxKey = 'main_box_key';
  static const _kPanicBoxKey = 'panic_box_key';
  static const _kSalt = 'app_salt'; // sel unique généré au setup

  Future<void> saveSetup({
    required String pinHash,
    required String panicPinHash,
    required String masterHash,
    required List<int> mainKey,
    required List<int> panicKey,
    required String salt,
  }) async {
    await _storage.write(key: _kPinHash, value: pinHash);
    await _storage.write(key: _kPanicPinHash, value: panicPinHash);
    await _storage.write(key: _kMasterPassHash, value: masterHash);
    await _storage.write(key: _kMainBoxKey, value: base64Encode(mainKey));
    await _storage.write(key: _kPanicBoxKey, value: base64Encode(panicKey));
    await _storage.write(key: _kSalt, value: salt);
  }

  Future<String?> getPinHash() => _storage.read(key: _kPinHash);
  Future<String?> getPanicPinHash() => _storage.read(key: _kPanicPinHash);
  Future<String?> getMasterHash() => _storage.read(key: _kMasterPassHash);
  Future<String?> getSalt() => _storage.read(key: _kSalt);

  Future<List<int>?> getMainKey() async {
    final str = await _storage.read(key: _kMainBoxKey);
    return str != null ? base64Decode(str) : null;
  }

  Future<List<int>?> getPanicKey() async {
    final str = await _storage.read(key: _kPanicBoxKey);
    return str != null ? base64Decode(str) : null;
  }

  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}