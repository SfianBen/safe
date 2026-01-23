import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/vault_repository.dart';
import '../../data/services/hive_service.dart';
import '../../data/models/password_entry.dart';

// repository instance
final vaultRepositoryProvider = Provider((ref) => VaultRepository(HiveService()));

// state notifier pour la liste des mdp
class VaultNotifier extends StateNotifier<List<PasswordEntry>> {
  final VaultRepository _repo;

  VaultNotifier(this._repo) : super([]);

  void loadEntries() {
    state = _repo.getAll();
  }

  Future<void> add(PasswordEntry entry) async {
    await _repo.addEntry(entry);
    loadEntries();
  }

  Future<void> update(PasswordEntry entry) async {
    await _repo.updateEntry(entry);
    loadEntries();
  }

  Future<void> delete(dynamic key) async {
    await _repo.deleteEntry(key);
    loadEntries();
  }

  void filter(String query, String category, bool onlyFavorites) {
    var list = _repo.getAll();
    if (query.isNotEmpty) {
      list = list.where((e) => e.title.toLowerCase().contains(query.toLowerCase()) || e.username.contains(query)).toList();
    }
    if (category != 'Tous') {
      list = list.where((e) => e.category == category).toList();
    }
    if (onlyFavorites) {
      list = list.where((e) => e.isFavorite).toList();
    }
    state = list;
  }
}

final vaultProvider = StateNotifierProvider<VaultNotifier, List<PasswordEntry>>((ref) {
  return VaultNotifier(ref.watch(vaultRepositoryProvider));
});