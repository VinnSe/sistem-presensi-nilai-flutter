import 'package:cloud_firestore/cloud_firestore.dart';

class SesiPresensiModel {
  final String id;
  final String kelasId;
  final int pertemuanKe;
  final DateTime tanggal;
  final String kodePresensi;
  final String dibukaOleh;
  final String status; // "aktif" atau "ditutup"

  SesiPresensiModel({
    required this.id,
    required this.kelasId,
    required this.pertemuanKe,
    required this.tanggal,
    required this.kodePresensi,
    required this.dibukaOleh,
    required this.status,
  });

  factory SesiPresensiModel.fromMap(Map<String, dynamic> map, String documentId) {
    return SesiPresensiModel(
      id: documentId,
      kelasId: map['kelasId'] ?? '',
      pertemuanKe: map['pertemuanKe'] ?? 0,
      tanggal: (map['tanggal'] as Timestamp).toDate(),
      kodePresensi: map['kodePresensi'] ?? '',
      dibukaOleh: map['dibukaOleh'] ?? '',
      status: map['status'] ?? 'aktif',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'kelasId': kelasId,
      'pertemuanKe': pertemuanKe,
      'tanggal': tanggal,
      'kodePresensi': kodePresensi,
      'dibukaOleh': dibukaOleh,
      'status': status,
      'waktuDibuka': DateTime.now(),
    };
  }
}