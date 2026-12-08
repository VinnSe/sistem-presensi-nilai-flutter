import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/kelas_model.dart';

class KelasService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // CREATE: membuat kelas baru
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

  // UPDATE: mengubah data kelas yang sudah ada
  Future<void> updateKelas({
    required String kelasId,
    required String namaMataKuliah,
    required String kodeMataKuliah,
    required String hari,
    required String jamMulai,
    required String jamSelesai,
  }) async {
    await _firestore.collection('kelas').doc(kelasId).update({
      'namaMataKuliah': namaMataKuliah,
      'kodeMataKuliah': kodeMataKuliah,
      'hari': hari,
      'jamMulai': jamMulai,
      'jamSelesai': jamSelesai,
      'updatedAt': DateTime.now(),
    });
  }

  // READ: daftar kelas milik seorang dosen (real-time)
  Stream<List<KelasModel>> getKelasByDosen(String dosenId) {
    return _firestore
        .collection('kelas')
        .where('dosenId', isEqualTo: dosenId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => KelasModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // READ: semua kelas (untuk mahasiswa browsing/join)
  Stream<List<KelasModel>> getAllKelas() {
    return _firestore.collection('kelas').snapshots().map((snapshot) =>
        snapshot.docs
            .map((doc) => KelasModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // DELETE: menghapus kelas
  Future<void> hapusKelas(String kelasId) async {
    await _firestore.collection('kelas').doc(kelasId).delete();
  }

  // Mahasiswa join ke sebuah kelas
  Future<void> joinKelas({
    required String kelasId,
    required String mahasiswaId,
    required String nama,
    required String nim,
  }) async {
    String docId = '${kelasId}_$mahasiswaId'; // ID unik gabungan kelas + mahasiswa

    await _firestore.collection('pendaftaran_kelas').doc(docId).set({
      'kelasId': kelasId,
      'mahasiswaId': mahasiswaId,
      'nama': nama,
      'nim': nim,
      'joinedAt': DateTime.now(),
    });
  }

  // Cek apakah mahasiswa sudah join kelas tertentu
  Future<bool> sudahJoinKelas(String kelasId, String mahasiswaId) async {
    String docId = '${kelasId}_$mahasiswaId';
    final doc =
        await _firestore.collection('pendaftaran_kelas').doc(docId).get();
    return doc.exists;
  }

  // Daftar kelas yang sudah di-join mahasiswa (real-time)
  Stream<List<KelasModel>> getKelasJoinedByMahasiswa(String mahasiswaId) {
    return _firestore
        .collection('pendaftaran_kelas')
        .where('mahasiswaId', isEqualTo: mahasiswaId)
        .snapshots()
        .asyncMap((snapshot) async {
      List<KelasModel> kelasList = [];
      for (var doc in snapshot.docs) {
        final kelasId = doc.data()['kelasId'] as String;
        final kelasDoc =
            await _firestore.collection('kelas').doc(kelasId).get();
        if (kelasDoc.exists) {
          kelasList.add(KelasModel.fromMap(kelasDoc.data()!, kelasDoc.id));
        }
      }
      return kelasList;
    });
  }
}