import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/kelas_model.dart';

class KelasService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Membuat kelas baru
  Future<void> buatKelas({
    required String namaMataKuliah,
    required String kodeMataKuliah,
    required String dosenId,
    required String hari,
    required String jamMulai,
    required String jamSelesai,
  }) async {
    KelasModel kelas = KelasModel(
      id: '', // id akan di-generate otomatis oleh Firestore
      namaMataKuliah: namaMataKuliah,
      kodeMataKuliah: kodeMataKuliah,
      dosenId: dosenId,
      hari: hari,
      jamMulai: jamMulai,
      jamSelesai: jamSelesai,
    );

    await _firestore.collection('kelas').add(kelas.toMap());
  }

  // Mendapatkan stream daftar kelas milik seorang dosen (real-time update)
  Stream<List<KelasModel>> getKelasByDosen(String dosenId) {
    return _firestore
        .collection('kelas')
        .where('dosenId', isEqualTo: dosenId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => KelasModel.fromMap(
                doc.data(), doc.id))
            .toList());
  }

  // Mendapatkan semua kelas (untuk mahasiswa browsing/join nanti)
  Stream<List<KelasModel>> getAllKelas() {
    return _firestore.collection('kelas').snapshots().map((snapshot) =>
        snapshot.docs
            .map((doc) => KelasModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Hapus kelas
  Future<void> hapusKelas(String kelasId) async {
    await _firestore.collection('kelas').doc(kelasId).delete();
  }
}