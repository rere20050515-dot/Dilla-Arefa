import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Mendapatkan data user saat ini
  User? get currentUser => _auth.currentUser;

  // Memeriksa peran user: Admin jika displayName diawali "ADMIN"
  bool get isAdmin {
    final user = _auth.currentUser;
    if (user == null) return false;
    final displayName = user.displayName ?? '';
    if (displayName.isNotEmpty) {
      return displayName.toUpperCase().startsWith('ADMIN');
    }
    final email = user.email?.toLowerCase() ?? '';
    return email.startsWith('admin') || email.contains('admin@');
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
