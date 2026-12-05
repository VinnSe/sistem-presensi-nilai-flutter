import 'package:flutter/material.dart';
import '../../models/kelas_model.dart';
import '../../services/auth_service.dart';
import '../../services/presensi_service.dart';

class DetailKelasMhsScreen extends StatefulWidget {
  final KelasModel kelas;

  const DetailKelasMhsScreen({super.key, required this.kelas});

  @override
  State<DetailKelasMhsScreen> createState() => _DetailKelasMhsScreenState();
}

class _DetailKelasMhsScreenState extends State<DetailKelasMhsScreen> {
  final PresensiService _presensiService = PresensiService();
  final AuthService _authService = AuthService();
  final _kodeController = TextEditingController();
  bool _isLoading = false;

  Future<void> _submitPresensi() async {
    if (_kodeController.text.trim().isEmpty) return;

    setState(() => _isLoading = true);

    final mahasiswaId = _authService.currentUser!.uid;
    final userData = await _authService.getUserData(mahasiswaId);

    if (userData == null) {
      setState(() => _isLoading = false);
      return;
    }

    String? error = await _presensiService.submitPresensi(
      kelasId: widget.kelas.id,
      mahasiswaId: mahasiswaId,
      nama: userData.nama,
      nim: userData.nimNip,
      kodeInput: _kodeController.text,
    );

    setState(() => _isLoading = false);

    if (!mounted) return;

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.kelas.namaMataKuliah)),
      body: Padding(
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
            const SizedBox(height: 24),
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
          ],
        ),
      ),
    );
  }
}