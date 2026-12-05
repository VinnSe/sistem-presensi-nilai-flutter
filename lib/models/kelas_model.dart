class KelasModel {
  final String id;
  final String namaMataKuliah;
  final String kodeMataKuliah;
  final String dosenId;
  final String hari;
  final String jamMulai;
  final String jamSelesai;

  KelasModel({
    required this.id,
    required this.namaMataKuliah,
    required this.kodeMataKuliah,
    required this.dosenId,
    required this.hari,
    required this.jamMulai,
    required this.jamSelesai,
  });

  factory KelasModel.fromMap(Map<String, dynamic> map, String documentId) {
    return KelasModel(
      id: documentId,
      namaMataKuliah: map['namaMataKuliah'] ?? '',
      kodeMataKuliah: map['kodeMataKuliah'] ?? '',
      dosenId: map['dosenId'] ?? '',
      hari: map['hari'] ?? '',
      jamMulai: map['jamMulai'] ?? '',
      jamSelesai: map['jamSelesai'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'namaMataKuliah': namaMataKuliah,
      'kodeMataKuliah': kodeMataKuliah,
      'dosenId': dosenId,
      'hari': hari,
      'jamMulai': jamMulai,
      'jamSelesai': jamSelesai,
      'createdAt': DateTime.now(),
    };
  }
}