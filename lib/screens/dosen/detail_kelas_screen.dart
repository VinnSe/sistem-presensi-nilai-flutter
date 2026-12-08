import 'package:flutter/material.dart';
import '../../models/kelas_model.dart';
import '../../services/auth_service.dart';
import '../../services/presensi_service.dart';
import 'rekap_presensi_screen.dart';
import 'input_nilai_screen.dart';

class DetailKelasScreen extends StatefulWidget {
  final KelasModel kelas;

  const DetailKelasScreen({super.key, required this.kelas});

  @override
  State<DetailKelasScreen> createState() => _DetailKelasScreenState();
}

class _DetailKelasScreenState extends State<DetailKelasScreen> {
  final PresensiService _presensiService = PresensiService();
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  Future<void> _bukaSesiPresensi() async {
    setState(() => _isLoading = true);

    // Cegah membuka sesi baru kalau masih ada sesi aktif
    final sesiAktif = await _presensiService.getSesiAktif(widget.kelas.id);
    if (sesiAktif != null) {
      setState(() => _isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Masih ada sesi yang aktif. Tutup dulu sebelum membuka sesi baru.'),
        ),
      );
      return;
    }

    String kode = await _presensiService.bukaSesiPresensi(
      kelasId: widget.kelas.id,
      dosenId: _authService.currentUser!.uid,
    );

    setState(() => _isLoading = false);

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Sesi Presensi Dibuka'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Bagikan kode ini ke mahasiswa:'),
            const SizedBox(height: 16),
            Text(
              kode,
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _konfirmasiTutupSesi(String sesiId, int pertemuanKe) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tutup Sesi?'),
        content: Text(
            'Sesi Pertemuan ke-$pertemuanKe akan ditutup. Mahasiswa tidak bisa lagi presensi di sesi ini.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Tutup Sesi'),
          ),
        ],
      ),
    );

    if (yakin == true) {
      await _presensiService.tutupSesi(sesiId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sesi Pertemuan ke-$pertemuanKe ditutup.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.kelas.namaMataKuliah)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.kelas.kodeMataKuliah,
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
                Text(
                  '${widget.kelas.hari}, ${widget.kelas.jamMulai} - ${widget.kelas.jamSelesai}',
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _bukaSesiPresensi,
                    icon: const Icon(Icons.qr_code),
                    label: Text(_isLoading
                        ? 'Membuka sesi...'
                        : 'Buka Sesi Presensi Baru'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => InputNilaiScreen(kelas: widget.kelas),
                        ),
                      );
                    },
                    icon: const Icon(Icons.grade),
                    label: const Text('Input Nilai Mahasiswa'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Riwayat Sesi Presensi',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _presensiService.getSesiByKelas(widget.kelas.id),
              builder: (context, snapshot) {
                // Keadaan ERROR
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Gagal memuat riwayat sesi.\n${snapshot.error}',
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
                    child: Text('Belum ada sesi presensi.'),
                  );
                }

                final sesiList = snapshot.data!;
                sesiList.sort((a, b) =>
                    (b['pertemuanKe'] as int).compareTo(a['pertemuanKe'] as int));

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: sesiList.length,
                  itemBuilder: (context, index) {
                    final sesi = sesiList[index];
                    bool aktif = sesi['status'] == 'aktif';

                    return Card(
                      child: ListTile(
                        title: Text('Pertemuan ke-${sesi['pertemuanKe']}'),
                        subtitle: Text('Kode: ${sesi['kodePresensi']}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (aktif)
                              TextButton(
                                onPressed: () => _konfirmasiTutupSesi(
                                  sesi['id'],
                                  sesi['pertemuanKe'],
                                ),
                                child: const Text('Tutup'),
                              ),
                            Chip(
                              label: Text(aktif ? 'Aktif' : 'Ditutup'),
                              backgroundColor:
                                  aktif ? Colors.green : Colors.grey,
                              labelStyle: const TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RekapPresensiScreen(
                                sesiId: sesi['id'],
                                pertemuanKe: sesi['pertemuanKe'],
                                kodePresensi: sesi['kodePresensi'],
                              ),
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
    );
  }
}