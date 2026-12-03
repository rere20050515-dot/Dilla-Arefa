import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart' as p;
import 'firebase_options.dart';
import 'provider_version/stock_provider.dart';
import 'services/auth_service.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Object? initError;
  try {
    if (kIsWeb) {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.web);
    } else {
      await Firebase.initializeApp();
    }
  } catch (e) {
    initError = e;
  }
  runApp(ProviderScope(child: MyApp(initError: initError)));
}

class MyApp extends StatelessWidget {
  final Object? initError;

  const MyApp({super.key, this.initError});

  @override
  Widget build(BuildContext context) {
    if (initError != null) {
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text('Gagal inisialisasi Firebase:\n$initError'),
            ),
          ),
        ),
      );
    }

    final authService = AuthService();
    return p.MultiProvider(
      providers: [
        p.ChangeNotifierProvider(create: (_) => StockProvider()),
      ],
      child: MaterialApp(
        title: 'Toko Inventaris RBAC',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true),
        home: authService.currentUser != null
            ? const HomeScreen()
            : const LoginScreen(),
      ),
    );
  }
}