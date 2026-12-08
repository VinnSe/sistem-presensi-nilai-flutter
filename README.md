# Absensi dan Presensi

Aplikasi mobile **Sistem Informasi Presensi & Nilai Kelas** berbasis Flutter dan Firebase. Dosen dapat mengelola kelas, membuka sesi presensi, dan menginput nilai. Mahasiswa dapat bergabung ke kelas, melakukan presensi dengan kode, dan melihat nilai serta riwayat kehadirannya.

Proyek ini dibuat sebagai tugas UAS mata kuliah **Pemrograman Mobile** (Program Studi Sistem Informasi, Fakultas Sains dan Teknologi).

## Fitur

### Umum
- Registrasi dan login dengan email dan password (Firebase Authentication)
- Dua peran pengguna: **Dosen** dan **Mahasiswa**, dengan tampilan sesuai peran

### Dosen
- Membuat kelas (nama, kode mata kuliah, hari, jam mulai dan selesai)
- Melihat daftar kelas yang dibuat
- Membuka sesi presensi baru (kode 6 digit dibuat otomatis)
- Menutup sesi presensi (tidak bisa membuka sesi baru selama masih ada sesi aktif)
- Melihat rekap kehadiran per pertemuan
- Menginput nilai Tugas, UTS, dan UAS per mahasiswa dengan nilai akhir otomatis

### Mahasiswa
- Melihat semua kelas dan bergabung (join) ke kelas
- Melihat daftar kelas yang diikuti
- Melakukan presensi dengan memasukkan kode dari dosen
- Melihat total kehadiran
- Melihat nilai Tugas, UTS, UAS, dan nilai akhir

### Perhitungan Nilai Akhir

```
Nilai Akhir = (Tugas x 20%) + (UTS x 30%) + (UAS x 50%)
```

## Teknologi

| Komponen | Teknologi |
|---|---|
| Framework | Flutter (Dart) |
| Autentikasi | Firebase Authentication |
| Database | Cloud Firestore (NoSQL, real-time) |
| Keamanan data | Firestore Security Rules |
| Platform target | Android |

## Struktur Proyek

```
lib/
├── main.dart
├── firebase_options.dart
├── models/        # Model data (User, Kelas, SesiPresensi, Kehadiran, Nilai)
├── services/      # Logika akses Firebase (Auth, Kelas, Presensi, Nilai)
└── screens/
    ├── auth/      # Login dan Register
    ├── dosen/     # Halaman khusus dosen
    └── mahasiswa/ # Halaman khusus mahasiswa
```

## Struktur Database (Firestore)

| Koleksi | Isi |
|---|---|
| `users` | Data akun (nama, email, role, NIM/NIP) |
| `kelas` | Data kelas yang dibuat dosen |
| `pendaftaran_kelas` | Relasi mahasiswa yang bergabung ke kelas |
| `sesi_presensi` | Sesi presensi per pertemuan (kode, status aktif/ditutup) |
| `kehadiran` | Catatan kehadiran mahasiswa per sesi |
| `nilai` | Nilai Tugas, UTS, UAS, dan nilai akhir |

## Cara Menjalankan

### Prasyarat
- Flutter SDK
- Android Studio atau VS Code dengan ekstensi Flutter dan Dart
- Perangkat Android (USB debugging) atau emulator
- Koneksi internet (data tersimpan di Firebase)

### Langkah

```bash
# 1. Clone repository
git clone https://github.com/VinnSe/sistem-presensi-nilai-flutter.git
cd sistem-presensi-nilai-flutter

# 2. Install dependensi
flutter pub get

# 3. Jalankan aplikasi
flutter run
```

Konfigurasi Firebase (`firebase_options.dart` dan `google-services.json`) sudah disertakan, sehingga aplikasi langsung terhubung ke project Firebase yang digunakan.

### Build APK

```bash
flutter build apk --release
```

Hasil build berada di `build/app/outputs/flutter-apk/app-release.apk`.

## Alur Penggunaan Singkat

1. **Dosen** mendaftar dengan peran Dosen, lalu membuat kelas.
2. **Mahasiswa** mendaftar dengan peran Mahasiswa, lalu bergabung ke kelas tersebut.
3. Dosen membuka sesi presensi dan membagikan kode 6 digit.
4. Mahasiswa memasukkan kode untuk presensi.
5. Dosen melihat rekap kehadiran dan menginput nilai.
6. Mahasiswa melihat nilai dan total kehadirannya.

## Keterbatasan

- Aplikasi membutuhkan koneksi internet karena data tersimpan di Firebase.
- Peran (dosen/mahasiswa) dipilih sendiri saat registrasi, belum ada verifikasi oleh admin.
- Validasi kode presensi dilakukan di sisi aplikasi (belum memakai Cloud Functions).
- Presensi menggunakan kode manual, belum mendukung QR Code atau verifikasi lokasi.
- Belum ada fitur ekspor laporan ke PDF.

## Pengembang

- **Nama:** (isi nama lengkap)
- **NIM:** (isi NIM)
- **Program Studi:** Sistem Informasi
- **Mata Kuliah:** Pemrograman Mobile