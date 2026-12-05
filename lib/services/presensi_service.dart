import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';

class PresensiService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Generate kode presensi acak 6 digit
  String _generateKode() {
    final random = Random();
    return (100000 + random.nextInt(900000)).toString();
  }

  // Dosen membuka sesi presensi baru
  Future<String> bukaSesiPresensi({
    required String kelasId,
    required String dosenId,
  }) async {
    // Hitung pertemuan ke berapa (berdasarkan jumlah sesi yang sudah ada)
    final existingSesi = await _firestore
        .collection('sesi_presensi')
        .where('kelasId', isEqualTo: kelasId)
        .get();
    int pertemuanKe = existingSesi.docs.length + 1;

    String kode = _generateKode();

    await _firestore.collection('sesi_presensi').add({
      'kelasId': kelasId,
      'pertemuanKe': pertemuanKe,
      'tanggal': DateTime.now(),
      'kodePresensi': kode,
      'dibukaOleh': dosenId,
      'status': 'aktif',
      'waktuDibuka': DateTime.now(),
    });

    return kode;
  }

  // Dosen menutup sesi presensi
  Future<void> tutupSesi(String sesiId) async {
    await _firestore.collection('sesi_presensi').doc(sesiId).update({
      'status': 'ditutup',
      'waktuDitutup': DateTime.now(),
    });
  }

  // Mendapatkan semua sesi presensi untuk sebuah kelas (real-time)
  Stream<List<Map<String, dynamic>>> getSesiByKelas(String kelasId) {
    return _firestore
        .collection('sesi_presensi')
        .where('kelasId', isEqualTo: kelasId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              data['id'] = doc.id;
              return data;
            }).toList());
  }

  // Mendapatkan sesi presensi yang sedang aktif untuk sebuah kelas
  Future<Map<String, dynamic>?> getSesiAktif(String kelasId) async {
    final snapshot = await _firestore
        .collection('sesi_presensi')
        .where('kelasId', isEqualTo: kelasId)
        .get();

    for (var doc in snapshot.docs) {
      if (doc.data()['status'] == 'aktif') {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }
    }
    return null;
  }

  // Mahasiswa submit presensi dengan kode
  Future<String?> submitPresensi({
    required String kelasId,
    required String mahasiswaId,
    required String nama,
    required String nim,
    required String kodeInput,
  }) async {
    final sesiAktif = await getSesiAktif(kelasId);

    if (sesiAktif == null) {
      return 'Belum ada sesi presensi yang dibuka dosen.';
    }

    if (sesiAktif['kodePresensi'] != kodeInput.trim()) {
      return 'Kode presensi salah.';
    }

    String sesiId = sesiAktif['id'];
    String docId = '${sesiId}_$mahasiswaId';

    // Cek apakah sudah pernah absen di sesi ini
    final existing = await _firestore.collection('kehadiran').doc(docId).get();
    if (existing.exists) {
      return 'Kamu sudah absen di sesi ini.';
    }

    await _firestore.collection('kehadiran').doc(docId).set({
      'sesiId': sesiId,
      'kelasId': kelasId,
      'mahasiswaId': mahasiswaId,
      'nama': nama,
      'nim': nim,
      'status': 'hadir',
      'waktuAbsen': DateTime.now(),
    });

    return null; // null artinya sukses
  }

  // Mendapatkan daftar kehadiran untuk sebuah sesi (rekap, real-time)
  Stream<List<Map<String, dynamic>>> getKehadiranBySesi(String sesiId) {
    return _firestore
        .collection('kehadiran')
        .where('sesiId', isEqualTo: sesiId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  // Riwayat kehadiran seorang mahasiswa di sebuah kelas
  Stream<List<Map<String, dynamic>>> getKehadiranMahasiswa(
      String kelasId, String mahasiswaId) {
    return _firestore
        .collection('kehadiran')
        .where('mahasiswaId', isEqualTo: mahasiswaId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => doc.data())
            .where((d) => d['kelasId'] == kelasId)
            .toList());
  }
}