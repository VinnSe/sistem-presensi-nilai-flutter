import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/kelas_service.dart';
import '../../models/kelas_model.dart';
import '../auth/login_screen.dart';
import 'buat_kelas_screen.dart';
import 'detail_kelas_screen.dart';

class DosenHomeScreen extends StatelessWidget {
  const DosenHomeScreen({super.key});

  Future<void> _konfirmasiHapus(
    BuildContext context,
    KelasService kelasService,
    KelasModel kelas,
  ) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Kelas?'),
        content: Text(
          'Kelas "${kelas.namaMataKuliah}" akan dihapus. Tindakan ini tidak bisa dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin == true) {
      await kelasService.hapusKelas(kelas.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Kelas "${kelas.namaMataKuliah}" dihapus.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();
    final KelasService kelasService = KelasService();
    final String dosenId = authService.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Dosen'),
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
        stream: kelasService.getKelasByDosen(dosenId),
        builder: (context, snapshot) {
          // Keadaan ERROR
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Gagal memuat data kelas.\n${snapshot.error}',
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
                'Belum ada kelas.\nTekan tombol + untuk membuat kelas baru.',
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
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BuatKelasScreen(
                              dosenId: dosenId,
                              kelas: kelas,
                            ),
                          ),
                        );
                      } else if (value == 'hapus') {
                        _konfirmasiHapus(context, kelasService, kelas);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'hapus', child: Text('Hapus')),
                    ],
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailKelasScreen(kelas: kelas),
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
            MaterialPageRoute(
              builder: (_) => BuatKelasScreen(dosenId: dosenId),
            ),
          );
        },
        tooltip: 'Buat Kelas',
        child: const Icon(Icons.add),
      ),
    );
  }
}