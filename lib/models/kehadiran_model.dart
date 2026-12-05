class KehadiranModel {
  final String mahasiswaId;
  final String nama;
  final String nim;
  final String status; // "hadir", "izin", "sakit", "alpa"

  KehadiranModel({
    required this.mahasiswaId,
    required this.nama,
    required this.nim,
    required this.status,
  });

  factory KehadiranModel.fromMap(Map<String, dynamic> map, String documentId) {
    return KehadiranModel(
      mahasiswaId: documentId,
      nama: map['nama'] ?? '',
      nim: map['nim'] ?? '',
      status: map['status'] ?? 'alpa',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nama': nama,
      'nim': nim,
      'status': status,
      'waktuAbsen': DateTime.now(),
    };
  }
}