import 'package:flutter/material.dart';
import '../../services/presensi_service.dart';

class RekapPresensiScreen extends StatelessWidget {
  final String sesiId;
  final int pertemuanKe;
  final String kodePresensi;

  const RekapPresensiScreen({
    super.key,
    required this.sesiId,
    required this.pertemuanKe,
    required this.kodePresensi,
  });

  @override
  Widget build(BuildContext context) {
    final PresensiService presensiService = PresensiService();

    return Scaffold(
      appBar: AppBar(title: Text('Rekap Pertemuan ke-$pertemuanKe')),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Text(
              'Kode Presensi: $kodePresensi',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: presensiService.getKehadiranBySesi(sesiId),
              builder: (context, snapshot) {
                // Keadaan ERROR
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Gagal memuat rekap kehadiran.\n${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                // Keadaan LOADING
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                // Keadaan KOSONG
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text('Belum ada mahasiswa yang presensi.'),
                  );
                }

                final kehadiranList = snapshot.data!;
                kehadiranList.sort((a, b) =>
                    (a['nama'] as String).compareTo(b['nama'] as String));

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Total Hadir: ${kehadiranList.length} mahasiswa',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: kehadiranList.length,
                        itemBuilder: (context, index) {
                          final kehadiran = kehadiranList[index];
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                child: Text('${index + 1}'),
                              ),
                              title: Text(kehadiran['nama'] ?? '-'),
                              subtitle: Text('NIM: ${kehadiran['nim'] ?? '-'}'),
                              trailing: const Chip(
                                label: Text('Hadir'),
                                backgroundColor: Colors.green,
                                labelStyle: TextStyle(color: Colors.white),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}