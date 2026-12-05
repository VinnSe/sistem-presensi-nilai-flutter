import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/kelas_service.dart';
import '../../models/kelas_model.dart';
import '../auth/login_screen.dart';
import 'daftar_kelas_screen.dart';
import 'detail_kelas_mhs_screen.dart';
class MahasiswaHomeScreen extends StatelessWidget {
  const MahasiswaHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();
    final KelasService kelasService = KelasService();
    final String mahasiswaId = authService.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Mahasiswa'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await authService.logout();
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
      body: StreamBuilder<List<KelasModel>>(
        stream: kelasService.getKelasJoinedByMahasiswa(mahasiswaId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'Kamu belum join kelas apapun.\nTekan tombol + untuk melihat semua kelas.',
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