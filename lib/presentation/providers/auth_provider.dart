import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/secure_storage_service.dart';
import '../../data/services/hive_service.dart';
import '../../core/utils/crypto_utils.dart';
import 'vault_provider.dart';

// etat de l'authentification
enum AuthStatus { unknown, setupRequired, locked, authenticated }
enum VaultType { main, panic }

class AuthState extends ChangeNotifier {
  AuthStatus status = AuthStatus.unknown;
  VaultType currentVault = VaultType.main;
  bool isSetupComplete = false;

  // pour le verrouillage auto
  Timer? _idleTimer;
  // paramètres configurables (mockés ou stockés dans prefs)
  int autoLockSeconds = 60;

  bool get isAuthenticated => status == AuthStatus.authenticated;

  void setStatus(AuthStatus newStatus) {
    status = newStatus;
    notifyListeners();
  }
}

final authProvider = ChangeNotifierProvider<AuthState>((ref) {
  return AuthState();
});

class AuthController {
  final Ref ref;
  final SecureStorageService _storage = SecureStorageService();

  AuthController(this.ref);

  Future<void> checkSetup() async {
    final salt = await _storage.getSalt();
    final state = ref.read(authProvider);
    if (salt == null) {
      state.isSetupComplete = false;
      state.setStatus(AuthStatus.setupRequired);
    } else {
      state.isSetupComplete = true;
      state.setStatus(AuthStatus.locked);
    }
  }

  Future<void> setup({
    required String pin,
    required String panicPin,
    required String masterPass,
  }) async {
    final salt = DateTime.now().toIso8601String(); // sel simple
    final pinHash = CryptoUtils.hashPin(pin, salt);
    final panicHash = CryptoUtils.hashPin(panicPin, salt);
    final masterHash = CryptoUtils.hashPin(masterPass, salt);

    final mainKey = CryptoUtils.generateHiveKey();
    final panicKey = CryptoUtils.generateHiveKey();

    await _storage.saveSetup(
      pinHash: pinHash,
      panicPinHash: panicHash,
      masterHash: masterHash,
      mainKey: mainKey,
      panicKey: panicKey,
      salt: salt,
    );

    await checkSetup();
  }

  // tentative de connexion
  Future<bool> login(String inputCode) async {
    final salt = await _storage.getSalt();
    if (salt == null) return false;

    final inputHash = CryptoUtils.hashPin(inputCode, salt);

    final storedPin = await _storage.getPinHash();
    final storedPanic = await _storage.getPanicPinHash();
    final storedMaster = await _storage.getMasterHash();

    final state = ref.read(authProvider);

    // 1. coffre principal
    if (inputHash == storedPin || inputHash == storedMaster) {
      final key = await _storage.getMainKey();
      if (key != null) {
        state.currentVault = VaultType.main;
        await ref.read(vaultRepositoryProvider).initialize(HiveService.mainBoxName, key);
        state.setStatus(AuthStatus.authenticated);
        startAutoLockTimer();
        return true;
      }
    }

    // 2. coffre panique
    if (inputHash == storedPanic) {
      final key = await _storage.getPanicKey();
      if (key != null) {
        state.currentVault = VaultType.panic;
        await ref.read(vaultRepositoryProvider).initialize(HiveService.panicBoxName, key);
        state.setStatus(AuthStatus.authenticated);
        startAutoLockTimer();
        return true;
      }
    }

    return false;
  }

  void logout() {
    ref.read(authProvider).setStatus(AuthStatus.locked);
    ref.read(vaultRepositoryProvider).close();
    _cancelTimer();
  }

  // logique timeout
  void startAutoLockTimer() {
    _cancelTimer();
    final state = ref.read(authProvider);
    state._idleTimer = Timer(Duration(seconds: state.autoLockSeconds), () {
      if (state.isAuthenticated) {
        logout();
      }
    });
  }

  void userActivityDetected() {
    if (ref.read(authProvider).isAuthenticated) {
      startAutoLockTimer(); // reset timer
    }
  }

  void _cancelTimer() {
    ref.read(authProvider)._idleTimer?.cancel();
  }

  // auto-wipe (terre brûlée)
  Future<void> wipeData() async {
    await _storage.clearAll();
    await HiveService().deleteBox(HiveService.mainBoxName);
    await HiveService().deleteBox(HiveService.panicBoxName);
    // kill app ou restart
    checkSetup();
  }
}

final authControllerProvider = Provider((ref) => AuthController(ref));