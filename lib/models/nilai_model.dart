class NilaiModel {
  final String id;
  final String kelasId;
  final String mahasiswaId;
  final String nama;
  final String nim;
  final double? tugas;
  final double? uts;
  final double? uas;

  NilaiModel({
    required this.id,
    required this.kelasId,
    required this.mahasiswaId,
    required this.nama,
    required this.nim,
    this.tugas,
    this.uts,
    this.uas,
  });

  // Hitung nilai akhir otomatis: 20% tugas + 30% UTS + 50% UAS
  double? get nilaiAkhir {
    if (tugas == null || uts == null || uas == null) return null;
    return (tugas! * 0.2) + (uts! * 0.3) + (uas! * 0.5);
  }

  factory NilaiModel.fromMap(Map<String, dynamic> map, String documentId) {
    return NilaiModel(
      id: documentId,
      kelasId: map['kelasId'] ?? '',
      mahasiswaId: map['mahasiswaId'] ?? '',
      nama: map['nama'] ?? '',
      nim: map['nim'] ?? '',
      tugas: map['tugas']?.toDouble(),
      uts: map['uts']?.toDouble(),
      uas: map['uas']?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'kelasId': kelasId,
      'mahasiswaId': mahasiswaId,
      'nama': nama,
      'nim': nim,
      'tugas': tugas,
      'uts': uts,
      'uas': uas,
      'nilaiAkhir': nilaiAkhir,
      'updatedAt': DateTime.now(),
    };
  }
}