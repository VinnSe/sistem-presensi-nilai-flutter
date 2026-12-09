import 'package:flutter_test/flutter_test.dart';
import 'package:sistem_presensi_nilai/models/kelas_model.dart';
import 'package:sistem_presensi_nilai/models/nilai_model.dart';
import 'package:sistem_presensi_nilai/models/user_model.dart';

void main() {
  group('NilaiModel', () {
    test('nilai akhir dihitung 20% tugas + 30% UTS + 50% UAS', () {
      final nilai = NilaiModel(
        id: 'n1',
        kelasId: 'k1',
        mahasiswaId: 'm1',
        nama: 'Kelvin',
        nim: '701240049',
        tugas: 100,
        uts: 75,
        uas: 80,
      );

      // (100 x 0,2) + (75 x 0,3) + (80 x 0,5) = 82,5
      expect(nilai.nilaiAkhir, 82.5);
    });

    test('nilai akhir null kalau salah satu komponen belum diisi', () {
      final nilai = NilaiModel(
        id: 'n1',
        kelasId: 'k1',
        mahasiswaId: 'm1',
        nama: 'Kelvin',
        nim: '701240049',
        tugas: 100,
        uts: 75,
        uas: null,
      );

      expect(nilai.nilaiAkhir, isNull);
    });
  });

  group('KelasModel', () {
    test('fromMap membaca semua field dengan benar', () {
      final kelas = KelasModel.fromMap({
        'namaMataKuliah': 'Pemrograman Mobile',
        'kodeMataKuliah': 'SIF65005',
        'dosenId': 'dosen1',
        'hari': 'Senin',
        'jamMulai': '13:00',
        'jamSelesai': '15:30',
      }, 'kelas1');

      expect(kelas.id, 'kelas1');
      expect(kelas.namaMataKuliah, 'Pemrograman Mobile');
      expect(kelas.hari, 'Senin');
      expect(kelas.jamSelesai, '15:30');
    });
  });

  group('UserModel', () {
    test('fromMap memakai string kosong untuk field yang tidak ada', () {
      final user = UserModel.fromMap({'nama': 'Kelvin'}, 'uid1');

      expect(user.uid, 'uid1');
      expect(user.nama, 'Kelvin');
      expect(user.email, '');
      expect(user.role, '');
    });
  });
}