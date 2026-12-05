import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream untuk memantau status login user secara real-time
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Mendapatkan user yang sedang login
  User? get currentUser => _auth.currentUser;

  // REGISTER
  Future<String?> register({
    required String nama,
    required String email,
    required String password,
    required String role,
    required String nimNip,
  }) async {
    try {
      // 1. Buat akun di Firebase Authentication
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      String uid = result.user!.uid;

      // 2. Simpan data tambahan (role, nama, dll) ke Firestore
      UserModel newUser = UserModel(
        uid: uid,
        nama: nama,
        email: email,
        role: role,
        nimNip: nimNip,
      );

      await _firestore.collection('users').doc(uid).set(newUser.toMap());

      return null; // null artinya sukses, tidak ada pesan error
    } on FirebaseAuthException catch (e) {
      return _getErrorMessage(e.code);
    } catch (e) {
      return 'Terjadi kesalahan: $e';
    }
  }

  // LOGIN
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return null; // sukses
    } on FirebaseAuthException catch (e) {
      return _getErrorMessage(e.code);
    } catch (e) {
      return 'Terjadi kesalahan: $e';
    }
  }

  // LOGOUT
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Ambil data user (termasuk role) dari Firestore berdasarkan UID
  Future<UserModel?> getUserData(String uid) async {
    DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    }
    return null;
  }

  // Helper untuk menerjemahkan error code Firebase ke pesan yang mudah dipahami
  String _getErrorMessage(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Email sudah terdaftar.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'weak-password':
        return 'Password terlalu lemah (minimal 6 karakter).';
      case 'user-not-found':
        return 'Akun tidak ditemukan.';
      case 'wrong-password':
        return 'Password salah.';
      case 'invalid-credential':
        return 'Email atau password salah.';
      default:
        return 'Terjadi kesalahan: $code';
    }
  }
}