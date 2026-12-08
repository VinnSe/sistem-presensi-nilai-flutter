import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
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
    // Data pengguna diambil dari Provider, bukan dari Firestore lagi
    final user = context.watch<AuthProvider>().user;
    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final KelasService kelasService = KelasService();
    final String dosenId = user.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Dosen'),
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
                'Halo, ${user.nama}',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<KelasModel>>(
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
          ),
        ],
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