import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter/services.dart';
import '../../providers/vault_provider.dart';
import '../../providers/auth_provider.dart';
import '../../../data/models/password_entry.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'Tous';

  @override
  void initState() {
    super.initState();
    // Charger les données à l'init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(vaultProvider.notifier).loadEntries();
    });
  }

  @override
  Widget build(BuildContext context) {
    final entries = ref.watch(vaultProvider);
    final authState = ref.watch(authProvider);

    // CORRECTION ICI : Logique de filtrage améliorée
    final displayList = entries.where((e) {
      // 1. Filtre par recherche texte
      final matchesSearch = e.title.toLowerCase().contains(_searchQuery.toLowerCase());

      // 2. Filtre par catégorie (Cas spécial pour "Favoris")
      bool matchesCat;
      if (_selectedCategory == 'Tous') {
        matchesCat = true;
      } else if (_selectedCategory == 'Favoris') {
        // Si on clique sur Favoris, on vérifie le booléen isFavorite
        matchesCat = e.isFavorite;
      } else {
        // Sinon on compare le nom de la catégorie
        matchesCat = e.category == _selectedCategory;
      }

      return matchesSearch && matchesCat;
    }).toList();

    return Listener(
      onPointerDown: (_) => ref.read(authControllerProvider).userActivityDetected(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(authState.currentVault == VaultType.panic ? "Coffre (Panic)" : "Mon Coffre"),
          actions: [
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () => context.go('/settings'),
            )
          ],
        ),
        body: Column(
          children: [
            // Barre de recherche
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: TextField(
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: "Rechercher...",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                  filled: true,
                ),
                onChanged: (v) => setState(() => _searchQuery = v),
              ),
            ),
            // Filtres catégories
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: ["Tous", "Favoris", "Social", "Banque", "Travail", "Autre"]
                    .map((cat) => Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    label: Text(cat),
                    selected: _selectedCategory == cat,
                    onSelected: (b) => setState(() => _selectedCategory = cat),
                    // Petite touche UI : mettre le chip Favoris en couleur
                    selectedColor: cat == 'Favoris' ? Colors.red.withOpacity(0.2) : null,
                  ),
                ))
                    .toList(),
              ),
            ),
            const Divider(),
            // Liste
            Expanded(
              child: displayList.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.folder_off, size: 48, color: Colors.grey.withOpacity(0.5)),
                    const SizedBox(height: 10),
                    const Text("Aucun élément trouvé"),
                  ],
                ),
              )
                  : ListView.builder(
                itemCount: displayList.length,
                itemBuilder: (context, index) {
                  final entry = displayList[index];
                  return _buildPasswordTile(entry, context)
                      .animate().fade().slideY(begin: 0.1, duration: 300.ms, delay: (50 * index).ms);
                },
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => context.go('/add'),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Widget _buildPasswordTile(PasswordEntry entry, BuildContext context) {
    return Dismissible(
      key: Key(entry.id),
      background: Container(color: Colors.red, alignment: Alignment.centerRight, padding: const EdgeInsets.all(20), child: const Icon(Icons.delete, color: Colors.white)),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        return await showDialog(
            context: context,
            builder: (c) => AlertDialog(
              title: const Text("Supprimer ?"),
              content: const Text("Cette action est irréversible."),
              actions: [
                TextButton(onPressed: () => Navigator.pop(c, false), child: const Text("Annuler")),
                TextButton(onPressed: () => Navigator.pop(c, true), child: const Text("Supprimer")),
              ],
            )
        );
      },
      onDismissed: (_) {
        ref.read(vaultProvider.notifier).delete(entry.key);
      },
      child: ListTile(
        leading: CircleAvatar(
          child: Icon(_getIconForCat(entry.category)),
        ),
        title: Text(entry.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(entry.username),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Indicateur visuel si c'est un favori dans la liste
            if (entry.isFavorite)
              const Padding(
                padding: EdgeInsets.only(right: 8.0),
                child: Icon(Icons.favorite, size: 16, color: Colors.red),
              ),
            if (entry.expiryDate != null)
              const Icon(Icons.timer, size: 16, color: Colors.orange),
            IconButton(
              icon: const Icon(Icons.copy),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: entry.password));
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Mot de passe copié !")));
              },
            ),
          ],
        ),
        onTap: () => context.go('/edit', extra: entry),
      ),
    );
  }

  IconData _getIconForCat(String cat) {
    switch(cat) {
      case 'Banque': return Icons.account_balance;
      case 'Social': return Icons.people;
      case 'Travail': return Icons.work;
      case 'Email': return Icons.email;
      default: return Icons.lock;
    }
  }
}