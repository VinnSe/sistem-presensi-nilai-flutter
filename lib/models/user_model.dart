class UserModel {
  final String uid;
  final String nama;
  final String email;
  final String role; // "dosen" atau "mahasiswa"
  final String nimNip;

  UserModel({
    required this.uid,
    required this.nama,
    required this.email,
    required this.role,
    required this.nimNip,
  });

  // Konversi dari Firestore (Map) ke objek UserModel
  factory UserModel.fromMap(Map<String, dynamic> map, String documentId) {
    return UserModel(
      uid: documentId,
      nama: map['nama'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? '',
      nimNip: map['nim_nip'] ?? '',
    );
  }

  // Konversi dari objek UserModel ke Map (untuk disimpan ke Firestore)
  Map<String, dynamic> toMap() {
    return {
      'nama': nama,
      'email': email,
      'role': role,
      'nim_nip': nimNip,
      'createdAt': DateTime.now(),
    };
  }
}