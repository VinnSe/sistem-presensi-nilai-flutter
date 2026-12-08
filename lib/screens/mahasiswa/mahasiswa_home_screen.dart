import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/kelas_service.dart';
import '../../models/kelas_model.dart';
import '../auth/login_screen.dart';
import 'daftar_kelas_screen.dart';
import 'detail_kelas_mhs_screen.dart';

class MahasiswaHomeScreen extends StatelessWidget {
  const MahasiswaHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final KelasService kelasService = KelasService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Mahasiswa'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (context.mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Halo, ${user.nama} (${user.nimNip})',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<KelasModel>>(
              stream: kelasService.getKelasJoinedByMahasiswa(user.uid),
              builder: (context, snapshot) {
                // Keadaan ERROR
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Gagal memuat kelas.\n${snapshot.error}',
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
                    child: Text(
                      'Kamu belum join kelas apapun.\nTekan tombol cari untuk melihat semua kelas.',
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                final kelasList = snapshot.data!;

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: kelasList.length,
                  itemBuilder: (context, index) {
                    final kelas = kelasList[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(kelas.namaMataKuliah),
                        subtitle: Text(
                          '${kelas.kodeMataKuliah} • ${kelas.hari}, ${kelas.jamMulai} - ${kelas.jamSelesai}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetailKelasMhsScreen(kelas: kelas),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DaftarKelasScreen()),
          );
        },
        tooltip: 'Lihat Semua Kelas',
        child: const Icon(Icons.search),
      ),
    );
  }
}