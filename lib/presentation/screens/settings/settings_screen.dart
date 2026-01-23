import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Paramètres")),
      body: ListView(
        children: [
          _sectionHeader("Apparence"),
          SwitchListTile(
            title: const Text("Mode Sombre"),
            value: settings.isDarkMode,
            onChanged: (v) => ref.read(settingsProvider.notifier).toggleTheme(v),
          ),
          _sectionHeader("Sécurité"),
          ListTile(
            title: const Text("Verrouiller maintenant"),
            leading: const Icon(Icons.lock),
            onTap: () {
              ref.read(authControllerProvider).logout();
            },
          ),
          SwitchListTile(
            title: const Text("Auto-Wipe (Terre brûlée)"),
            subtitle: const Text("Efface TOUT après X échecs"),
            value: settings.autoWipeEnabled,
            onChanged: (v) {
              // Dans une vraie app, demander confirmation PIN ici
              ref.read(settingsProvider.notifier).state = settings.copyWith(autoWipeEnabled: v);
            },
          ),
          if (settings.autoWipeEnabled)
            ListTile(
              title: Text("Seuil d'échecs : ${settings.wipeThreshold}"),
              trailing: const Icon(Icons.edit),
            ),
          const Divider(),
          ListTile(
            title: const Text("Détruire le coffre"),
            subtitle: const Text("Action irréversible"),
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            textColor: Colors.red,
            onTap: () async {
              final confirm = await showDialog(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: const Text("ATTENTION"),
                    content: const Text("Vous allez tout perdre."),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(c, false), child: const Text("Annuler")),
                      FilledButton(
                          style: FilledButton.styleFrom(backgroundColor: Colors.red),
                          onPressed: () => Navigator.pop(c, true),
                          child: const Text("Détruire")
                      ),
                    ],
                  )
              );

              if (confirm == true) {
                ref.read(authControllerProvider).wipeData();
              }
            },
          )
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(title, style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
    );
  }
}