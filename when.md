# DOKUMEN SOURCE CODE LENGKAP PROYEK (when.md)
**Lokasi Folder Proyek:** `C:\Users\ADVAN\Documents\latihan_pert3`

---

## DAFTAR ISI FILE
1. [pubspec.yaml](#1-pubspecyaml)
2. [lib/main.dart](#2-libmaindart)
3. [lib/firebase_options.dart](#3-libfirebase_optionsdart)
4. [lib/models/item_model.dart](#4-libmodelsitem_modeldart)
5. [lib/models/supplier_model.dart](#5-libmodelssupplier_modeldart)
6. [lib/services/auth_service.dart](#6-libservicesauth_servicedart)
7. [lib/services/database_service.dart](#7-libservicesdatabase_servicedart)
8. [lib/services/supplier_api_service.dart](#8-libservicessupplier_api_servicedart)
9. [lib/utils/stock_validator.dart](#9-libutilsstock_validatordart)
10. [lib/provider_version/stock_provider.dart](#10-libprovider_versionstock_providerdart)
11. [lib/provider_version/stock_provider_screen.dart](#11-libprovider_versionstock_provider_screendart)
12. [lib/riverpod_version/stock_riverpod.dart](#12-libriverpod_versionstock_riverpoddart)
13. [lib/riverpod_version/stock_riverpod_screen.dart](#13-libriverpod_versionstock_riverpod_screendart)
14. [lib/external_api_version/supplier_screen.dart](#14-libexternal_api_versionsupplier_screendart)
15. [lib/screens/login_screen.dart](#15-libscreenslogin_screendart)
16. [lib/screens/home_screen.dart](#16-libscreenshome_screendart)
17. [test/stock_validator_test.dart](#17-teststock_validator_testdart)
18. [web/index.html](#18-webindexhtml)

---

### 1. pubspec.yaml
```yaml
name: latihan_pert3
description: "A new Flutter project."
publish_to: 'none'

version: 1.0.0+1

environment:
  sdk: ^3.11.0

dependencies:
  flutter:
    sdk: flutter

  # Pustaka State Management  
  provider: ^6.1.2
  flutter_riverpod: ^2.5.1

  # Pustaka Integrasi API Eksternal
  http: ^1.2.0
  url_launcher: ^6.3.0

  # Pustaka Firebase
  firebase_core: ^3.6.0
  firebase_auth: ^5.3.1
  cloud_firestore: ^5.4.4

  cupertino_icons: ^1.0.8

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0

flutter:
  uses-material-design: true
```

---

### 2. lib/main.dart
```dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart' as p;

import 'firebase_options.dart';
import 'provider_version/stock_provider.dart';
import 'services/auth_service.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

// ==========================================
// INISIALISASI FIREBASE
// ==========================================
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const ProviderScope(child: MyApp()));
}

// ==========================================
// APLIKASI UTAMA
// ==========================================
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();

    return p.MultiProvider(
      providers: [
        p.ChangeNotifierProvider(create: (_) => StockProvider()),
      ],
      child: MaterialApp(
        title: 'Smart Inventory Toko',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.indigo,
        ),
        // Pengaturan halaman awal berdasarkan status autentikasi
        home: authService.currentUser != null
            ? const HomeScreen()
            : const LoginScreen(),
      ),
    );
  }
}
```

---

### 3. lib/firebase_options.dart
```dart
// File: lib/firebase_options.dart
// Konfigurasi Firebase Options untuk Android dan Web (Chrome)
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAHl3ZgYwicghrMQcpGFMKRdCzF9i3O5rU',
    appId: '1:376174296532:web:56d7b0b923a17068832a41',
    messagingSenderId: '376174296532',
    projectId: 'toko-inventaris-app-a4c33',
    authDomain: 'toko-inventaris-app-a4c33.firebaseapp.com',
    storageBucket: 'toko-inventaris-app-a4c33.firebasestorage.app',
    measurementId: 'G-EZ8MRYDLVD',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDhUa5KzQWrxL0EqLCXUfeS5y-FpjEkxUw',
    appId: '1:376174296532:android:6e4e1c8e45d2ca21832a41',
    messagingSenderId: '376174296532',
    projectId: 'toko-inventaris-app-a4c33',
    storageBucket: 'toko-inventaris-app-a4c33.firebasestorage.app',
  );
}
```

---

### 4. lib/models/item_model.dart
```dart
class ItemModel {
  final String id;
  final String name;
  final int stock;

  ItemModel({required this.id, required this.name, required this.stock});

  // Mengubah data Firestore menjadi objek ItemModel
  factory ItemModel.fromMap(String id, Map<String, dynamic> data) {
    return ItemModel(
      id: id,
      name: data['name'] ?? '',
      stock: (data['stock'] as num?)?.toInt() ?? 0,
    );
  }

  // Mengubah objek ItemModel menjadi Map
  Map<String, dynamic> toMap() {
    return {'name': name, 'stock': stock};
  }

  // Memperbarui sebagian data objek
  ItemModel copyWith({String? id, String? name, int? stock}) {
    return ItemModel(
      id: id ?? this.id,
      name: name ?? this.name,
      stock: stock ?? this.stock,
    );
  }
}
```

---

### 5. lib/models/supplier_model.dart
```dart
class SupplierModel {
  final int id;
  final String supplierName;
  final String contactPerson;
  final String phone;
  final String city;
  final String lat;
  final String lng;

  SupplierModel({
    required this.id,
    required this.supplierName,
    required this.contactPerson,
    required this.phone,
    required this.city,
    required this.lat,
    required this.lng,
  });

  factory SupplierModel.fromJson(Map<String, dynamic> json) {
    return SupplierModel(
      id: json['id'],
      supplierName: json['company']['name'] ?? 'Pemasok Umum',
      contactPerson: json['name'],
      phone: json['phone'],
      city: json['address']['city'],
      lat: json['address']['geo']['lat'],
      lng: json['address']['geo']['lng'],
    );
  }
}
```

---

### 6. lib/services/auth_service.dart
```dart
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Mendapatkan data user saat ini
  User? get currentUser => _auth.currentUser;

  // Memeriksa peran user: Admin jika nama diawali "ADMIN:" atau "Admin:" atau email admin
  bool get isAdmin {
    final user = _auth.currentUser;
    if (user == null) return false;
    final displayName = user.displayName ?? '';
    final email = user.email?.toLowerCase() ?? '';
    return displayName.toUpperCase().startsWith("ADMIN:") ||
        displayName.toUpperCase().contains("ADMIN") ||
        email.startsWith("admin") ||
        email.contains("admin@");
  }

  // Registrasi Akun dengan Peran
  Future<User?> registerWithRole({
    required String email,
    required String password,
    required String role, // 'Admin' atau 'Kasir'
  }) async {
    try {
      UserCredential res = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      // Simpan role pada displayName untuk simulasi RBAC
      await res.user
          ?.updateDisplayName("${role.toUpperCase()}:${email.split('@')[0]}");
      await res.user?.reload();
      return _auth.currentUser;
    } catch (e) {
      throw Exception('Gagal Registrasi: $e');
    }
  }

  // Login Akun
  Future<User?> signIn({
    required String email,
    required String password,
    String? role,
  }) async {
    try {
      UserCredential res = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (role != null && role.isNotEmpty) {
        await res.user
            ?.updateDisplayName("${role.toUpperCase()}:${email.split('@')[0]}");
        await res.user?.reload();
      }
      return _auth.currentUser;
    } catch (e) {
      throw Exception('Gagal Login: $e');
    }
  }

  // Logout
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
```

---

### 7. lib/services/database_service.dart
```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/item_model.dart';

class DatabaseService {
  final CollectionReference<Map<String, dynamic>> items =
      FirebaseFirestore.instance.collection('products');

  // ==========================================
  // READ: Mengambil data barang secara real-time
  // ==========================================
  Stream<List<ItemModel>> getItems() {
    return items.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return ItemModel.fromMap(doc.id, doc.data());
      }).toList();
    });
  }

  // ==========================================
  // CREATE: Menambahkan barang baru
  // ==========================================
  Future<void> addItem(String name, int stock) async {
    await items.add({'name': name, 'stock': stock});
  }

  // ==========================================
  // UPDATE: Memperbarui stok barang
  // ==========================================
  Future<void> updateStock(String id, int stock) async {
    await items.doc(id).update({'stock': stock});
  }

  // ==========================================
  // UPDATE: Memperbarui seluruh informasi barang
  // ==========================================
  Future<void> updateItem(String id, String name, int stock) async {
    await items.doc(id).update({'name': name, 'stock': stock});
  }

  // ==========================================
  // DELETE: Menghapus barang
  // ==========================================
  Future<void> deleteItem(String id) async {
    await items.doc(id).delete();
  }
}
```

---

### 8. lib/services/supplier_api_service.dart
```dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/supplier_model.dart';

class SupplierApiService {
  static const String endpoint = 'https://jsonplaceholder.typicode.com/users';

  // Mengambil daftar suplier dari API secara asynchronous
  Future<List<SupplierModel>> getSuppliers() async {
    final response = await http.get(Uri.parse(endpoint));

    if (response.statusCode == 200) {
      List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((item) => SupplierModel.fromJson(item)).toList();
    } else {
      throw Exception('Gagal memuat data pemasok dari server');
    }
  }
}
```

---

### 9. lib/utils/stock_validator.dart
```dart
class StockValidator {
  // ==========================================
  // VALIDASI NAMA BARANG
  // ==========================================
  static bool isValidName(String name) {
    return name.trim().isNotEmpty;
  }

  // ==========================================
  // VALIDASI JUMLAH STOK
  // ==========================================
  static bool isValidStock(int? stock) {
    return stock != null && stock >= 0;
  }

  // ==========================================
  // VALIDASI PENGURANGAN STOK
  // ==========================================
  static bool canReduceStock(int stock) {
    return stock > 0;
  }

  // ==========================================
  // VALIDASI KESELURUHAN DATA BARANG
  // ==========================================
  static bool isValidItem(String name, int? stock) {
    return isValidName(name) && isValidStock(stock);
  }
}
```

---

### 10. lib/provider_version/stock_provider.dart
```dart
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

    if (FirebaseAuth.instance.currentUser != null) {
      _startListening();
    }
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
```

---

### 11. lib/provider_version/stock_provider_screen.dart
```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'stock_provider.dart';
import '../services/auth_service.dart';
import '../utils/stock_validator.dart';

class StockProviderScreen extends StatelessWidget {
  const StockProviderScreen({super.key});

  // ==========================================
  // DIALOG TAMBAH BARANG
  // ==========================================
  void _showAddDialog(BuildContext context) {
    final nameController = TextEditingController();
    final stockController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Tambah Barang Baru'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Barang',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: stockController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Stok Awal',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();
                final stock = int.tryParse(stockController.text.trim());

                // VALIDASI DATA
                if (!StockValidator.isValidItem(name, stock)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Nama barang atau jumlah stok tidak valid!',
                      ),
                    ),
                  );
                  return;
                }

                try {
                  await context.read<StockProvider>().addNewItem(
                        name,
                        stock!,
                      );
                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Gagal menyimpan data: $e'),
                    ),
                  );
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    ).then((_) {
      nameController.dispose();
      stockController.dispose();
    });
  }

  // ==========================================
  // DIALOG EDIT BARANG
  // ==========================================
  void _showEditDialog(
    BuildContext context,
    String id,
    String oldName,
    int oldStock,
  ) {
    final nameController = TextEditingController(text: oldName);
    final stockController = TextEditingController(text: oldStock.toString());

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Edit Barang'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Barang',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: stockController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Jumlah Stok',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();
                final stock = int.tryParse(stockController.text.trim());

                // VALIDASI DATA
                if (!StockValidator.isValidItem(name, stock)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Data barang tidak valid!'),
                    ),
                  );
                  return;
                }

                try {
                  await context.read<StockProvider>().editItem(
                        id,
                        name,
                        stock!,
                      );
                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Gagal mengubah data: $e'),
                    ),
                  );
                }
              },
              child: const Text('Perbarui'),
            ),
          ],
        );
      },
    ).then((_) {
      nameController.dispose();
      stockController.dispose();
    });
  }

  // ==========================================
  // KONFIRMASI HAPUS BARANG
  // ==========================================
  void _confirmDelete(
    BuildContext context,
    String id,
  ) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Hapus Barang'),
          content: const Text(
            'Apakah Anda yakin ingin menghapus barang ini?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                try {
                  await context.read<StockProvider>().deleteItem(id);
                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Gagal menghapus barang: $e'),
                    ),
                  );
                }
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  // ==========================================
  // TAMPILAN UTAMA
  // ==========================================
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StockProvider>();
    final bool isAdmin = AuthService().isAdmin;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stok Barang (Provider)'),
        backgroundColor: Colors.blue.shade100,
      ),
      // ======================================
      // KONDISI TAMPILAN
      // ======================================
      body: provider.isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : provider.error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          'Error: ${provider.error}',
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.refresh),
                        onPressed: () => context.read<StockProvider>().refresh(),
                        label: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                )
              : provider.items.isEmpty
                  ? const Center(
                      child: Text('Belum ada data barang'),
                    )
                  : ListView.builder(
                      itemCount: provider.items.length,
                      itemBuilder: (context, index) {
                        final item = provider.items[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: ListTile(
                            leading: const CircleAvatar(
                              child: Icon(Icons.inventory),
                            ),
                            title: Text(
                              item.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              'Sisa Stok: ${item.stock} unit',
                            ),
                            trailing: Wrap(
                              spacing: 0,
                              children: [
                                // KURANGI STOK
                                IconButton(
                                  icon: const Icon(
                                    Icons.remove_circle_outline,
                                    color: Colors.red,
                                  ),
                                  onPressed: item.stock > 0
                                      ? () async {
                                          try {
                                            await context
                                                .read<StockProvider>()
                                                .reduceStock(item.id);
                                          } catch (e) {
                                            if (!context.mounted) return;
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'Gagal mengurangi stok: $e',
                                                ),
                                              ),
                                            );
                                          }
                                        }
                                      : null,
                                ),
                                // FITUR KHUSUS ADMIN
                                if (isAdmin) ...[
                                  // TAMBAH STOK
                                  IconButton(
                                    icon: const Icon(
                                      Icons.add_circle_outline,
                                      color: Colors.green,
                                    ),
                                    onPressed: () async {
                                      try {
                                        await context
                                            .read<StockProvider>()
                                            .addStock(item.id);
                                      } catch (e) {
                                        if (!context.mounted) return;
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Gagal menambah stok: $e',
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                  // EDIT BARANG
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Colors.blue,
                                    ),
                                    onPressed: () {
                                      _showEditDialog(
                                        context,
                                        item.id,
                                        item.name,
                                        item.stock,
                                      );
                                    },
                                  ),
                                  // HAPUS BARANG
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    onPressed: () {
                                      _confirmDelete(
                                        context,
                                        item.id,
                                      );
                                    },
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
      // ======================================
      // TOMBOL TAMBAH BARANG
      // KHUSUS ADMIN
      // ======================================
      floatingActionButton: isAdmin
          ? FloatingActionButton(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              onPressed: () {
                _showAddDialog(context);
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
```

---

### 12. lib/riverpod_version/stock_riverpod.dart
```dart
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

    if (FirebaseAuth.instance.currentUser != null) {
      _startListening();
    }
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
```

---

### 13. lib/riverpod_version/stock_riverpod_screen.dart
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'stock_riverpod.dart';
import '../services/auth_service.dart';
import '../utils/stock_validator.dart';

class StockRiverpodScreen extends ConsumerWidget {
  const StockRiverpodScreen({super.key});

  // ==========================================
  // DIALOG TAMBAH BARANG
  // ==========================================
  void _showAddDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    final stockController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Tambah Barang Baru'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Barang',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: stockController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Stok Awal',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();
                final stock = int.tryParse(
                  stockController.text.trim(),
                );

                // VALIDASI DATA
                if (!StockValidator.isValidItem(name, stock)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Nama barang atau jumlah stok tidak valid!',
                      ),
                    ),
                  );
                  return;
                }

                try {
                  await ref
                      .read(stockRiverpodProvider.notifier)
                      .addNewItem(name, stock!);

                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Gagal menyimpan data: $e'),
                    ),
                  );
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    ).then((_) {
      nameController.dispose();
      stockController.dispose();
    });
  }

  // ==========================================
  // DIALOG EDIT BARANG
  // ==========================================
  void _showEditDialog(
    BuildContext context,
    WidgetRef ref,
    String id,
    String oldName,
    int oldStock,
  ) {
    final nameController = TextEditingController(
      text: oldName,
    );
    final stockController = TextEditingController(
      text: oldStock.toString(),
    );

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Edit Barang'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Barang',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: stockController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Jumlah Stok',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();
                final stock = int.tryParse(
                  stockController.text.trim(),
                );

                // VALIDASI DATA
                if (!StockValidator.isValidItem(name, stock)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Data barang tidak valid!'),
                    ),
                  );
                  return;
                }

                try {
                  await ref
                      .read(stockRiverpodProvider.notifier)
                      .editItem(id, name, stock!);

                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Gagal mengubah data: $e'),
                    ),
                  );
                }
              },
              child: const Text('Perbarui'),
            ),
          ],
        );
      },
    ).then((_) {
      nameController.dispose();
      stockController.dispose();
    });
  }

  // ==========================================
  // KONFIRMASI HAPUS BARANG
  // ==========================================
  void _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Hapus Barang'),
          content: const Text(
            'Apakah Anda yakin ingin menghapus barang ini?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                try {
                  await ref
                      .read(stockRiverpodProvider.notifier)
                      .deleteItem(id);

                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Gagal menghapus barang: $e'),
                    ),
                  );
                }
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  // ==========================================
  // TAMPILAN UTAMA
  // ==========================================
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(stockRiverpodProvider);
    final bool isAdmin = AuthService().isAdmin;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stok Barang (Riverpod)'),
        backgroundColor: Colors.teal.shade100,
      ),
      // ======================================
      // DAFTAR BARANG
      // ======================================
      body: items.isEmpty
          ? const Center(
              child: Text('Belum ada data barang'),
            )
          : ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.inventory),
                    ),
                    title: Text(
                      item.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      'Sisa Stok: ${item.stock} unit',
                    ),
                    trailing: Wrap(
                      spacing: 0,
                      children: [
                        // KURANGI STOK
                        IconButton(
                          icon: const Icon(
                            Icons.remove_circle_outline,
                            color: Colors.red,
                          ),
                          onPressed: item.stock > 0
                              ? () async {
                                  try {
                                    await ref
                                        .read(stockRiverpodProvider.notifier)
                                        .reduceStock(item.id);
                                  } catch (e) {
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Gagal mengurangi stok: $e',
                                        ),
                                      ),
                                    );
                                  }
                                }
                              : null,
                        ),
                        // FITUR KHUSUS ADMIN
                        if (isAdmin) ...[
                          // TAMBAH STOK
                          IconButton(
                            icon: const Icon(
                              Icons.add_circle_outline,
                              color: Colors.green,
                            ),
                            onPressed: () async {
                              try {
                                await ref
                                    .read(stockRiverpodProvider.notifier)
                                    .addStock(item.id);
                              } catch (e) {
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Gagal menambah stok: $e',
                                    ),
                                  ),
                                );
                              }
                            },
                          ),
                          // EDIT BARANG
                          IconButton(
                            icon: const Icon(
                              Icons.edit,
                              color: Colors.blue,
                            ),
                            onPressed: () {
                              _showEditDialog(
                                context,
                                ref,
                                item.id,
                                item.name,
                                item.stock,
                              );
                            },
                          ),
                          // HAPUS BARANG
                          IconButton(
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.red,
                            ),
                            onPressed: () {
                              _confirmDelete(
                                context,
                                ref,
                                item.id,
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
      // ======================================
      // TOMBOL TAMBAH BARANG
      // KHUSUS ADMIN
      // ======================================
      floatingActionButton: isAdmin
          ? FloatingActionButton(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
              onPressed: () {
                _showAddDialog(context, ref);
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
```

---

### 14. lib/external_api_version/supplier_screen.dart
```dart
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/supplier_model.dart';
import '../services/supplier_api_service.dart';

class SupplierScreen extends StatefulWidget {
  const SupplierScreen({super.key});

  @override
  State<SupplierScreen> createState() => _SupplierScreenState();
}

class _SupplierScreenState extends State<SupplierScreen> {
  final SupplierApiService _apiService = SupplierApiService();
  late Future<List<SupplierModel>> _supplierFuture;

  @override
  void initState() {
    super.initState();
    _supplierFuture = _apiService.getSuppliers();
  }

  // 1. Integrasi WhatsApp API (Kirim Pesan Pemesanan Stok Otomatis)
  Future<void> _orderViaWhatsApp(SupplierModel supplier) async {
    const String waNumber = "6281234567890";
    final String pesan = Uri.encodeComponent(
      "Halo ${supplier.contactPerson} (${supplier.supplierName}), "
      "kami ingin memesan ulang (restock) barang untuk inventaris toko kami di ${supplier.city}. "
      "Mohon kirimkan katalog dan penawaran harga terbaru. Terima kasih!",
    );

    final Uri waUrl = Uri.parse("https://wa.me/$waNumber?text=$pesan");

    if (await canLaunchUrl(waUrl)) {
      await launchUrl(waUrl, mode: LaunchMode.externalApplication);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka aplikasi WhatsApp.')),
      );
    }
  }

  // 2. Integrasi Google Maps API (Buka Lokasi Gudang)
  Future<void> _openWarehouseLocation(String lat, String lng, String name) async {
    final Uri mapsUrl = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=$lat,$lng",
    );

    if (await canLaunchUrl(mapsUrl)) {
      await launchUrl(mapsUrl, mode: LaunchMode.externalApplication);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membuka titik lokasi di Google Maps.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Pemasok (REST API)'),
        backgroundColor: Colors.amber.shade200,
      ),
      body: FutureBuilder<List<SupplierModel>>(
        future: _supplierFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Terjadi error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Data pemasok kosong.'));
          }

          final suppliers = snapshot.data!;
          return ListView.builder(
            itemCount: suppliers.length,
            itemBuilder: (context, index) {
              final item = suppliers[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.amber.shade100,
                    child: const Icon(Icons.storefront, color: Colors.brown),
                  ),
                  title: Text(
                    item.supplierName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    "PIC: ${item.contactPerson}\nKota: ${item.city} | Telp: ${item.phone}",
                  ),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Tombol Google Maps
                      IconButton(
                        icon: const Icon(Icons.pin_drop, color: Colors.red),
                        tooltip: 'Lokasi Gudang Pemasok',
                        onPressed: () => _openWarehouseLocation(item.lat, item.lng, item.supplierName),
                      ),
                      // Tombol WhatsApp
                      IconButton(
                        icon: const Icon(Icons.chat, color: Colors.green),
                        tooltip: 'Pesan Restock Barang',
                        onPressed: () => _orderViaWhatsApp(item),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
```

---

### 15. lib/screens/login_screen.dart
```dart
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _selectedRole = 'Kasir'; // Pilihan role bawaan
  bool _isLoading = false;

  void _handleAuth(bool isRegister) async {
    setState(() => _isLoading = true);
    try {
      if (isRegister) {
        await _authService.registerWithRole(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
          role: _selectedRole,
        );
      } else {
        await _authService.signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
          role: _selectedRole,
        );
      }
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login Toko - Firebase Auth')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.lock_person, size: 80, color: Colors.indigo),
              const SizedBox(height: 20),
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.key),
                ),
              ),
              const SizedBox(height: 15),
              // Dropdown Penentuan Hak Akses / Role (Untuk Registrasi / Login)
              DropdownButtonFormField<String>(
                value: _selectedRole,
                decoration: const InputDecoration(
                  labelText: 'Pilih Hak Akses (Role)',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Admin',
                    child: Text('Admin (Akses Penuh)'),
                  ),
                  DropdownMenuItem(
                    value: 'Kasir',
                    child: Text('Kasir / Staff (Hanya Jual)'),
                  ),
                ],
                onChanged: (val) => setState(() => _selectedRole = val!),
              ),
              const SizedBox(height: 24),
              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else ...[
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => _handleAuth(false),
                  child: const Text('MASUK (LOGIN)'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () => _handleAuth(true),
                  child: const Text('DAFTAR AKUN BARU'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
```

---

### 16. lib/screens/home_screen.dart
```dart
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../provider_version/stock_provider_screen.dart';
import '../riverpod_version/stock_riverpod_screen.dart';
import '../external_api_version/supplier_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();
    final user = authService.currentUser;
    final bool isAdmin = authService.isAdmin;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Toko'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar',
            onPressed: () async {
              await authService.signOut();
              if (!context.mounted) return;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // INFORMASI PENGGUNA
              Card(
                color: isAdmin ? Colors.blue.shade50 : Colors.teal.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(
                        'Selamat Datang, ${user?.email ?? "Pengguna"}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: () async {
                          final currentIsAdmin = authService.isAdmin;
                          final newRole = currentIsAdmin ? 'KASIR' : 'ADMIN';
                          final emailPrefix =
                              user?.email?.split('@')[0] ?? 'User';
                          await user?.updateDisplayName("$newRole:$emailPrefix");
                          await user?.reload();
                          if (context.mounted) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const HomeScreen(),
                              ),
                            );
                          }
                        },
                        child: Chip(
                          avatar: Icon(
                            isAdmin ? Icons.admin_panel_settings : Icons.badge,
                          ),
                          label: Text(
                            isAdmin
                                ? 'Peran: ADMINISTRATOR (Klik untuk ubah)'
                                : 'Peran: KASIR / STAFF (Klik untuk jadi Admin)',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // PROVIDER
              ElevatedButton.icon(
                icon: const Icon(Icons.inventory),
                label: const Text('Kelola Stok Inventaris (Provider)'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const StockProviderScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),

              // RIVERPOD
              ElevatedButton.icon(
                icon: const Icon(Icons.bolt),
                label: const Text('Kelola Stok Inventaris (Riverpod)'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const StockRiverpodScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),

              // API EKSTERNAL
              if (isAdmin)
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber.shade800,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.local_shipping),
                  label: const Text('Order Pemasok & Google Maps'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SupplierScreen(),
                      ),
                    );
                  },
                )
              else
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Text(
                      'Menu pemesanan pemasok hanya dapat diakses Admin.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
```

---

### 17. test/stock_validator_test.dart
```dart
import 'package:flutter_test/flutter_test.dart';
import '../lib/utils/stock_validator.dart';

void main() {
  group('PENGUJIAN STOCK VALIDATOR', () {
    // ==========================================
    // TEST 1: VALIDASI NAMA BARANG
    // ==========================================
    test('Nama barang harus diisi', () {
      expect(
        StockValidator.isValidName('Buku Tulis'),
        true,
      );

      expect(
        StockValidator.isValidName(''),
        false,
      );

      expect(
        StockValidator.isValidName(' '),
        false,
      );
    });

    // ==========================================
    // TEST 2: VALIDASI JUMLAH STOK
    // ==========================================
    test('Stok tidak boleh negatif', () {
      expect(
        StockValidator.isValidStock(20),
        true,
      );

      expect(
        StockValidator.isValidStock(0),
        true,
      );

      expect(
        StockValidator.isValidStock(-5),
        false,
      );

      expect(
        StockValidator.isValidStock(null),
        false,
      );
    });

    // ==========================================
    // TEST 3: VALIDASI PENGURANGAN STOK
    // ==========================================
    test('Stok hanya dapat dikurangi jika lebih dari nol', () {
      expect(
        StockValidator.canReduceStock(10),
        true,
      );

      expect(
        StockValidator.canReduceStock(1),
        true,
      );

      expect(
        StockValidator.canReduceStock(0),
        false,
      );
    });

    // ==========================================
    // TEST 4: VALIDASI KESELURUHAN BARANG
    // ==========================================
    test('Data barang harus memenuhi seluruh validasi', () {
      expect(
        StockValidator.isValidItem('Pulpen', 15),
        true,
      );

      expect(
        StockValidator.isValidItem('', 15),
        false,
      );

      expect(
        StockValidator.isValidItem('Pulpen', -2),
        false,
      );

      expect(
        StockValidator.isValidItem('', -2),
        false,
      );
    });
  });
}
```

---

### 18. web/index.html
```html
<!DOCTYPE html>
<html>
<head>
  <base href="$FLUTTER_BASE_HREF">

  <meta charset="UTF-8">
  <meta content="IE=Edge" http-equiv="X-UA-Compatible">
  <meta name="description" content="A new Flutter project.">

  <!-- iOS meta tags & icons -->
  <meta name="mobile-web-app-capable" content="yes">
  <meta name="apple-mobile-web-app-status-bar-style" content="black">
  <meta name="apple-mobile-web-app-title" content="latihan_pert3">
  <link rel="apple-touch-icon" href="icons/Icon-192.png">

  <!-- Favicon -->
  <link rel="icon" type="image/png" href="favicon.png"/>

  <title>latihan_pert3</title>
  <link rel="manifest" href="manifest.json">
</head>
<body>
  <script src="flutter_bootstrap.js" async></script>
</body>
</html>
```
