import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/item_model.dart';
import '../services/database_service.dart';

// ==========================================
// DATABASE SERVICE PROVIDER
// ==========================================
final databaseProvider = Provider<DatabaseService>((ref) {
  return DatabaseService();
});

// ==========================================
// STATE NOTIFIER
// ==========================================
class StockNotifier extends StateNotifier<List<ItemModel>> {
  final DatabaseService _database;
  StreamSubscription<List<ItemModel>>? _subscription;
  StreamSubscription<User?>? _authSubscription;

  StockNotifier(this._database) : super([]) {
    _listenItems();
  }

  // ==========================================
  // READ: Memantau data Firestore
  // ==========================================
  void _listenItems() {
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        _startListening();
      } else {
        _subscription?.cancel();
        state = [];
      }
    });
  }

  void _startListening() {
    _subscription?.cancel();
    _subscription = _database.getItems().listen(
      (data) {
        state = data;
      },
      onError: (e) {
        // Error ditampilkan melalui mekanisme logging pada pengembangan aplikasi.
      },
    );
  }

  // ==========================================
  // CREATE: Menambahkan barang
  // ==========================================
  Future<void> addNewItem(String name, int stock) async {
    await _database.addItem(name, stock);
  }

  Future<void> addItem(String name, int stock) async {
    await addNewItem(name, stock);
  }

  // ==========================================
  // UPDATE: Menambah stok
  // ==========================================
  Future<void> addStock(String id) async {
    final item = state.firstWhere((e) => e.id == id);
    await _database.updateStock(id, item.stock + 1);
  }

  // ==========================================
  // UPDATE: Mengurangi stok
  // ==========================================
  Future<void> reduceStock(String id) async {
    final item = state.firstWhere((e) => e.id == id);
    if (item.stock > 0) {
      await _database.updateStock(id, item.stock - 1);
    }
  }

  // ==========================================
  // UPDATE: Mengedit barang
  // ==========================================
  Future<void> editItem(String id, String name, int stock) async {
    await _database.updateItem(id, name, stock);
  }

  // ==========================================
  // DELETE: Menghapus barang
  // ==========================================
  Future<void> deleteItem(String id) async {
    await _database.deleteItem(id);
  }

  // ==========================================
  // DISPOSE
  // ==========================================
  @override
  void dispose() {
    _subscription?.cancel();
    _authSubscription?.cancel();
    super.dispose();
  }
}

// ==========================================
// STATE NOTIFIER PROVIDER
// ==========================================
final stockRiverpodProvider =
    StateNotifierProvider<StockNotifier, List<ItemModel>>((ref) {
  final database = ref.watch(databaseProvider);
  return StockNotifier(database);
});
