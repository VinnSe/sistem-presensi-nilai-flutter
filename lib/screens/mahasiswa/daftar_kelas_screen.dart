import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/kelas_service.dart';
import '../../models/kelas_model.dart';

class DaftarKelasScreen extends StatefulWidget {
  const DaftarKelasScreen({super.key});

  @override
  State<DaftarKelasScreen> createState() => _DaftarKelasScreenState();
}

class _DaftarKelasScreenState extends State<DaftarKelasScreen> {
  final AuthService _authService = AuthService();
  final KelasService _kelasService = KelasService();

  // Menyimpan status join tiap kelas secara lokal, supaya bisa langsung update UI
  final Map<String, bool> _statusJoin = {};

  @override
  Widget build(BuildContext context) {
    final String mahasiswaId = _authService.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: const Text('Semua Kelas')),
      body: StreamBuilder<List<KelasModel>>(
        stream: _kelasService.getAllKelas(),
        builder: (context, snapshot) {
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

              // Kalau status belum dicek, cek sekali dan simpan ke cache lokal
              if (!_statusJoin.containsKey(kelas.id)) {
                _kelasService.sudahJoinKelas(kelas.id, mahasiswaId).then((value) {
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
                            final userData =
                                await _authService.getUserData(mahasiswaId);
                            if (userData == null) return;

                            await _kelasService.joinKelas(
                              kelasId: kelas.id,
                              mahasiswaId: mahasiswaId,
                              nama: userData.nama,
                              nim: userData.nimNip,
                            );

                            if (!mounted) return;

                            setState(() => _statusJoin[kelas.id] = true);

                            ScaffoldMessenger.of(context).showSnackBar(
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