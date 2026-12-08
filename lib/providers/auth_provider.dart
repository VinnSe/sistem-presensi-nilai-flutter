import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

/// Menyimpan data pengguna yang sedang login agar bisa dipakai
/// oleh banyak halaman tanpa mengambil ulang dari Firestore.
class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _user;
  bool _isLoading = false;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isDosen => _user?.role == 'dosen';

  /// Mengembalikan null kalau sukses, atau pesan error kalau gagal.
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    String? error = await _authService.login(email: email, password: password);

    if (error == null) {
      final uid = _authService.currentUser!.uid;
      _user = await _authService.getUserData(uid);
      if (_user == null) {
        error = 'Data pengguna tidak ditemukan.';
      }
    }

    _isLoading = false;
    notifyListeners();
    return error;
  }

  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    notifyListeners();
  }
}