import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/kelas_service.dart';
import '../../models/kelas_model.dart';

class DaftarKelasScreen extends StatefulWidget {
  const DaftarKelasScreen({super.key});

  @override
  State<DaftarKelasScreen> createState() => _DaftarKelasScreenState();
}

class _DaftarKelasScreenState extends State<DaftarKelasScreen> {
  final KelasService _kelasService = KelasService();

  // Menyimpan status join tiap kelas secara lokal, supaya UI langsung update
  final Map<String, bool> _statusJoin = {};

  @override
  Widget build(BuildContext context) {
    // read: cukup membaca data pengguna sekali
    final user = context.read<AuthProvider>().user!;

    return Scaffold(
      appBar: AppBar(title: const Text('Semua Kelas')),
      body: StreamBuilder<List<KelasModel>>(
        stream: _kelasService.getAllKelas(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Gagal memuat daftar kelas.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Belum ada kelas tersedia.'));
          }

          final kelasList = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: kelasList.length,
            itemBuilder: (context, index) {
              final kelas = kelasList[index];

              // Cek status join sekali, lalu simpan di cache lokal
              if (!_statusJoin.containsKey(kelas.id)) {
                _kelasService.sudahJoinKelas(kelas.id, user.uid).then((value) {
                  if (mounted) {
                    setState(() => _statusJoin[kelas.id] = value);
                  }
                });
              }

              bool sudahJoin = _statusJoin[kelas.id] ?? false;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text(kelas.namaMataKuliah),
                  subtitle: Text(
                    '${kelas.kodeMataKuliah} • ${kelas.hari}, ${kelas.jamMulai} - ${kelas.jamSelesai}',
                  ),
                  trailing: sudahJoin
                      ? const Chip(
                          label: Text('Sudah Join'),
                          backgroundColor: Colors.green,
                          labelStyle: TextStyle(color: Colors.white),
                        )
                      : ElevatedButton(
                                                    onPressed: () async {
                            // Ambil messenger SEBELUM await, supaya context
                            // tidak dipakai setelah proses asinkron
                            final messenger = ScaffoldMessenger.of(context);

                            // Nama dan NIM diambil dari Provider
                            await _kelasService.joinKelas(
                              kelasId: kelas.id,
                              mahasiswaId: user.uid,
                              nama: user.nama,
                              nim: user.nimNip,
                            );

                            if (!mounted) return;

                            setState(() => _statusJoin[kelas.id] = true);

                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                    'Berhasil join ${kelas.namaMataKuliah}'),
                              ),
                            );
                          },
                          child: const Text('Join'),
                        ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}