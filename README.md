# Absensi dan Presensi

Aplikasi mobile **Sistem Informasi Presensi & Nilai Kelas** berbasis Flutter dan Firebase.

## Masalah yang Diselesaikan

Presensi di kelas masih sering dicatat manual (kertas atau tanda tangan), sehingga mudah hilang, sulit direkap, dan rawan titip absen. Nilai mahasiswa juga tersebar di banyak catatan. Aplikasi ini memusatkan data kelas, presensi, dan nilai dalam satu sistem: dosen membuka sesi presensi dengan kode, mahasiswa melakukan presensi dengan memasukkan kode, dan keduanya dapat melihat rekap dan nilai secara langsung.

## Identitas

- **Nama:** Kelvin Septio
- **NIM:** 701240049
- **Kelas:** SI 5C
- **Mata Kuliah:** Pemrograman Mobile (SIF65005)
- **Dosen Pengampu:** Ahmad Nasukha, S.Hum., M.S.I
- **Program Studi:** Sistem Informasi, UIN Sulthan Thaha Saifuddin Jambi

## Fitur

**Umum**
- Registrasi, login, dan logout (Firebase Authentication)
- Dua peran pengguna: Dosen dan Mahasiswa

**Dosen**
- CRUD kelas: buat, lihat, ubah, dan hapus (dengan dialog konfirmasi)
- Buka sesi presensi (kode 6 digit otomatis) dan tutup sesi
- Rekap kehadiran per pertemuan
- Input nilai Tugas, UTS, UAS dengan nilai akhir otomatis

**Mahasiswa**
- Lihat semua kelas dan bergabung (join)
- Presensi dengan kode dari dosen
- Lihat total kehadiran, nilai, dan nilai akhir

Rumus nilai akhir: `(Tugas x 20%) + (UTS x 30%) + (UAS x 50%)`

## Screenshot

| Login | Dashboard Dosen | Detail Kelas Dosen |
|---|---|---|
| ![Login](screenshots/01_login.png) | ![Dashboard Dosen](screenshots/02_dashboard_dosen.png) | ![Detail Kelas Dosen](screenshots/03_detail_kelas_dosen.png) |

| Rekap Presensi | Input Nilai | Dashboard Mahasiswa |
|---|---|---|
| ![Rekap](screenshots/04_rekap_presensi.png) | ![Input Nilai](screenshots/05_input_nilai.png) | ![Dashboard Mahasiswa](screenshots/06_dashboard_mahasiswa.png) |

| Detail Kelas Mahasiswa |
|---|
| ![Detail Mahasiswa](screenshots/07_detail_kelas_mahasiswa.png) |

## Teknologi dan Paket

| Komponen | Versi / Keterangan |
|---|---|
| Flutter | 3.47.2 (Dart 3.x, Material 3) |
| firebase_core | ^3.6.0 (terpasang 3.15.2) |
| firebase_auth | ^5.3.1 (terpasang 5.7.0) |
| cloud_firestore | ^5.4.3 (terpasang 5.6.12) |
| provider | ^6.1.2 (state management) |
| cupertino_icons | ^1.0.8 |
| flutter_launcher_icons | ^0.14.3 (dev, pembuat ikon aplikasi) |
| Backend | Firebase (Authentication dan Cloud Firestore) |

## Struktur Proyek

```
lib/
├── main.dart
├── firebase_options.dart
├── models/      # User, Kelas, SesiPresensi, Kehadiran, Nilai
├── providers/   # AuthProvider
├── services/    # Auth, Kelas, Presensi, Nilai (akses Firebase)
└── screens/
    ├── auth/        # Login, Register
    ├── dosen/       # Dashboard, Buat/Edit Kelas, Detail Kelas, Rekap, Input Nilai
    └── mahasiswa/   # Dashboard, Daftar Kelas, Detail Kelas
test/
└── model_test.dart
```

## Cara Menjalankan

```bash
git clone https://github.com/VinnSe/uas-mobile-701240049-absensi-presensi.git
cd uas-mobile-701240049-absensi-presensi
flutter pub get
flutter run
```

Konfigurasi Firebase (`firebase_options.dart` dan `android/app/google-services.json`) sudah disertakan, sehingga aplikasi langsung terhubung ke project Firebase yang dipakai. Kunci di file tersebut adalah identitas klien, bukan rahasia server; keamanan data dijaga oleh Firestore Security Rules. Aplikasi membutuhkan koneksi internet.

Menjalankan test dan analisis kode:

```bash
flutter analyze
flutter test
```

Membuat APK release:

```bash
flutter build apk --release
```

## Unduh APK dan Video

- **APK Release:** https://github.com/VinnSe/uas-pemrograman_mobile-701240049-absensi_dan_presensi/releases/tag/v1.0.0
- **Video penjelasan:** ISI_TAUTAN_VIDEO

## Akun Uji

| Peran | Email | Password |
|---|---|---|
| Dosen | kelvinradit123@gmail.com | 571121 |
| Mahasiswa | kelvinseptio679@gmail.com | 571121 |

## Aset dan Sumber

- Paket dari pub.dev sebagaimana tabel di atas
- Ikon aplikasi dibuat dengan bantuan AI (Claude), kemudian dipasang dengan flutter_launcher_icons
- Alat bantu AI (Claude) dipakai untuk membantu penulisan sebagian kode; rinciannya ada di lampiran laporan

## Keterbatasan

- Membutuhkan koneksi internet karena data tersimpan di Firebase
- Peran dipilih sendiri saat registrasi, belum ada verifikasi admin
- Validasi kode presensi dilakukan di sisi aplikasi
- Presensi memakai kode manual, belum QR Code atau verifikasi lokasi
- Data turunan (pendaftaran, sesi, nilai) tidak otomatis terhapus saat kelas dihapus