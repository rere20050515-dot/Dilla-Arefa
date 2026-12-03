import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/item_model.dart';
import '../services/database_service.dart';

class StockProvider with ChangeNotifier {
  final DatabaseService _database = DatabaseService();

  List<ItemModel> _items = [];
  List<ItemModel> get items => _items;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  StreamSubscription<List<ItemModel>>? _subscription;
  StreamSubscription<User?>? _authSubscription;

  // ==========================================
  // CONSTRUCTOR
  // ==========================================
  StockProvider() {
    _listenItems();
  }

  // ==========================================
  // READ: Memantau perubahan data Firestore
  // ==========================================
  void _listenItems() {
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        _startListening();
      } else {
        _subscription?.cancel();
        _items = [];
        _isLoading = false;
        notifyListeners();
      }
    });
  }

  void _startListening() {
    _subscription?.cancel();
    _isLoading = true;
    _error = null;
    notifyListeners();

    _subscription = _database.getItems().listen(
      (data) {
        _items = data;
        _isLoading = false;
        _error = null;

        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  void refresh() {
    _startListening();
  }

  // ==========================================
  // CREATE: Menambahkan barang baru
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
    final item = _items.firstWhere((e) => e.id == id);

    await _database.updateStock(id, item.stock + 1);
  }

  // ==========================================
  // UPDATE: Mengurangi stok
  // ==========================================
  Future<void> reduceStock(String id) async {
    final item = _items.firstWhere((e) => e.id == id);

    if (item.stock > 0) {
      await _database.updateStock(id, item.stock - 1);
    }
  }

  // ==========================================
  // UPDATE: Mengubah data barang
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
