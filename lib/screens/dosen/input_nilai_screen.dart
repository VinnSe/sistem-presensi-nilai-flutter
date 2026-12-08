import 'package:flutter/material.dart';
import '../../models/kelas_model.dart';
import '../../services/nilai_service.dart';

class InputNilaiScreen extends StatelessWidget {
  final KelasModel kelas;

  const InputNilaiScreen({super.key, required this.kelas});

  void _dialogInput(
    BuildContext context,
    NilaiService service,
    Map<String, dynamic> mhs,
    Map<String, dynamic>? nilai,
  ) {
    final tugasC =
        TextEditingController(text: nilai?['tugas']?.toString() ?? '');
    final utsC = TextEditingController(text: nilai?['uts']?.toString() ?? '');
    final uasC = TextEditingController(text: nilai?['uas']?.toString() ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(mhs['nama'] ?? '-'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _field(tugasC, 'Nilai Tugas (20%)'),
            const SizedBox(height: 12),
            _field(utsC, 'Nilai UTS (30%)'),
            const SizedBox(height: 12),
            _field(uasC, 'Nilai UAS (50%)'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              await service.simpanNilai(
                kelasId: kelas.id,
                mahasiswaId: mhs['mahasiswaId'],
                nama: mhs['nama'] ?? '',
                nim: mhs['nim'] ?? '',
                tugas: double.tryParse(tugasC.text.trim()),
                uts: double.tryParse(utsC.text.trim()),
                uas: double.tryParse(uasC.text.trim()),
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Widget _field(TextEditingController c, String label) {
    return TextField(
      controller: c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget _pesanTengah(String pesan) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(pesan, textAlign: TextAlign.center),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = NilaiService();

    return Scaffold(
      appBar: AppBar(title: Text('Nilai - ${kelas.namaMataKuliah}')),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: service.getMahasiswaByKelas(kelas.id),
        builder: (context, mhsSnap) {
          // Keadaan ERROR
          if (mhsSnap.hasError) {
            return _pesanTengah(
                'Gagal memuat daftar mahasiswa.\n${mhsSnap.error}');
          }

          // Keadaan LOADING
          if (!mhsSnap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final mhsList = mhsSnap.data!;

          // Keadaan KOSONG
          if (mhsList.isEmpty) {
            return _pesanTengah('Belum ada mahasiswa yang join kelas ini.');
          }

          return StreamBuilder<Map<String, Map<String, dynamic>>>(
            stream: service.getNilaiByKelas(kelas.id),
            builder: (context, nilaiSnap) {
              if (nilaiSnap.hasError) {
                return _pesanTengah('Gagal memuat nilai.\n${nilaiSnap.error}');
              }

              final nilaiMap = nilaiSnap.data ?? {};

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: mhsList.length,
                itemBuilder: (context, i) {
                  final mhs = mhsList[i];
                  final nilai = nilaiMap[mhs['mahasiswaId']];
                  final akhir = nilai?['nilaiAkhir'];

                  return Card(
                    child: ListTile(
                      title: Text(mhs['nama'] ?? '-'),
                      subtitle: Text(
                        'NIM: ${mhs['nim'] ?? '-'}\n'
                        'Tugas: ${nilai?['tugas'] ?? '-'} | '
                        'UTS: ${nilai?['uts'] ?? '-'} | '
                        'UAS: ${nilai?['uas'] ?? '-'}',
                      ),
                      isThreeLine: true,
                      trailing: Text(
                        akhir != null
                            ? (akhir as num).toStringAsFixed(1)
                            : '-',
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      onTap: () => _dialogInput(context, service, mhs, nilai),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}