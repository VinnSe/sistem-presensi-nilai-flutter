import 'package:cloud_firestore/cloud_firestore.dart';

class NilaiService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Daftar mahasiswa yang terdaftar di sebuah kelas
  Stream<List<Map<String, dynamic>>> getMahasiswaByKelas(String kelasId) {
    return _firestore
        .collection('pendaftaran_kelas')
        .where('kelasId', isEqualTo: kelasId)
        .snapshots()
        .map((s) => s.docs.map((d) => d.data()).toList());
  }

  // Semua nilai dalam sebuah kelas (key: mahasiswaId)
  Stream<Map<String, Map<String, dynamic>>> getNilaiByKelas(String kelasId) {
    return _firestore
        .collection('nilai')
        .where('kelasId', isEqualTo: kelasId)
        .snapshots()
        .map((s) => {
              for (var d in s.docs) d.data()['mahasiswaId'] as String: d.data()
            });
  }

  // Nilai seorang mahasiswa di semua kelas
  Stream<List<Map<String, dynamic>>> getNilaiByMahasiswa(String mahasiswaId) {
    return _firestore
        .collection('nilai')
        .where('mahasiswaId', isEqualTo: mahasiswaId)
        .snapshots()
        .map((s) => s.docs.map((d) => d.data()).toList());
  }

  // Simpan / update nilai
  Future<void> simpanNilai({
    required String kelasId,
    required String mahasiswaId,
    required String nama,
    required String nim,
    double? tugas,
    double? uts,
    double? uas,
  }) async {
    double? nilaiAkhir;
    if (tugas != null && uts != null && uas != null) {
      nilaiAkhir = (tugas * 0.2) + (uts * 0.3) + (uas * 0.5);
    }

    await _firestore
        .collection('nilai')
        .doc('${kelasId}_$mahasiswaId')
        .set({
      'kelasId': kelasId,
      'mahasiswaId': mahasiswaId,
      'nama': nama,
      'nim': nim,
      'tugas': tugas,
      'uts': uts,
      'uas': uas,
      'nilaiAkhir': nilaiAkhir,
      'updatedAt': DateTime.now(),
    });
  }
}