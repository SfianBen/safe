import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// gestion simple des préférences (thème, config)
class SettingsState {
  final bool isDarkMode;
  final bool autoWipeEnabled;
  final int wipeThreshold;

  SettingsState({
    this.isDarkMode = false,
    this.autoWipeEnabled = false,
    this.wipeThreshold = 10,
  });

  SettingsState copyWith({bool? isDarkMode, bool? autoWipeEnabled, int? wipeThreshold}) {
    return SettingsState(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      autoWipeEnabled: autoWipeEnabled ?? this.autoWipeEnabled,
      wipeThreshold: wipeThreshold ?? this.wipeThreshold,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier() : super(SettingsState()) {
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    state = SettingsState(
      isDarkMode: prefs.getBool('darkMode') ?? false,
      autoWipeEnabled: prefs.getBool('autoWipe') ?? false,
      wipeThreshold: prefs.getInt('wipeThreshold') ?? 10,
    );
  }

  Future<void> toggleTheme(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', isDark);
    state = state.copyWith(isDarkMode: isDark);
  }

// ... autres méthodes de save
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) => SettingsNotifier());