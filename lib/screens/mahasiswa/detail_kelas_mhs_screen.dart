import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/kelas_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/presensi_service.dart';
import '../../services/nilai_service.dart';

class DetailKelasMhsScreen extends StatefulWidget {
  final KelasModel kelas;

  const DetailKelasMhsScreen({super.key, required this.kelas});

  @override
  State<DetailKelasMhsScreen> createState() => _DetailKelasMhsScreenState();
}

class _DetailKelasMhsScreenState extends State<DetailKelasMhsScreen> {
  final PresensiService _presensiService = PresensiService();
  final NilaiService _nilaiService = NilaiService();
  final _kodeController = TextEditingController();
  bool _isLoading = false;

  Future<void> _submitPresensi() async {
    if (_kodeController.text.trim().isEmpty) return;

    // Data mahasiswa diambil dari Provider
    final user = context.read<AuthProvider>().user!;

    setState(() => _isLoading = true);

    String? error = await _presensiService.submitPresensi(
      kelasId: widget.kelas.id,
      mahasiswaId: user.uid,
      nama: user.nama,
      nim: user.nimNip,
      kodeInput: _kodeController.text,
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'Presensi berhasil!')),
    );

    if (error == null) {
      _kodeController.clear();
    }
  }

  @override
  void dispose() {
    _kodeController.dispose();
    super.dispose();
  }

  Widget _nilaiItem(String label, dynamic value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 4),
        Text(
          value != null ? (value as num).toStringAsFixed(1) : '-',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final mahasiswaId = context.read<AuthProvider>().user!.uid;

    return Scaffold(
      appBar: AppBar(title: Text(widget.kelas.namaMataKuliah)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            widget.kelas.kodeMataKuliah,
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
          Text(
            '${widget.kelas.hari}, ${widget.kelas.jamMulai} - ${widget.kelas.jamSelesai}',
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 24),

          // ===== PRESENSI =====
          const Text(
            'Masukkan Kode Presensi',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _kodeController,
            decoration: const InputDecoration(
              labelText: 'Kode (6 digit)',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            maxLength: 6,
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _submitPresensi,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(_isLoading ? 'Mengirim...' : 'Submit Presensi'),
            ),
          ),
          const SizedBox(height: 8),
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: _presensiService.getKehadiranMahasiswa(
                widget.kelas.id, mahasiswaId),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Text('Gagal memuat data kehadiran.');
              }
              final total = snapshot.data?.length ?? 0;
              return Text(
                'Total kehadiran kamu: $total pertemuan',
                style: const TextStyle(fontWeight: FontWeight.w500),
              );
            },
          ),

          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),

          // ===== NILAI =====
          const Text(
            'Nilai Saya',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: _nilaiService.getNilaiByMahasiswa(mahasiswaId),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Gagal memuat nilai.'),
                  ),
                );
              }

              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final nilaiKelas = snapshot.data!
                  .where((n) => n['kelasId'] == widget.kelas.id)
                  .toList();

              if (nilaiKelas.isEmpty) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Nilai belum diinput oleh dosen.'),
                  ),
                );
              }

              final n = nilaiKelas.first;

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _nilaiItem('Tugas', n['tugas']),
                          _nilaiItem('UTS', n['uts']),
                          _nilaiItem('UAS', n['uas']),
                        ],
                      ),
                      const Divider(height: 32),
                      const Text('Nilai Akhir',
                          style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 4),
                      Text(
                        n['nilaiAkhir'] != null
                            ? (n['nilaiAkhir'] as num).toStringAsFixed(1)
                            : '-',
                        style: const TextStyle(
                            fontSize: 32, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}