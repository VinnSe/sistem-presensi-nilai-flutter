import 'package:flutter/material.dart';
import '../../models/kelas_model.dart';
import '../../services/kelas_service.dart';

class BuatKelasScreen extends StatefulWidget {
  final String dosenId;
  final KelasModel? kelas; // null = mode buat, terisi = mode edit

  const BuatKelasScreen({super.key, required this.dosenId, this.kelas});

  @override
  State<BuatKelasScreen> createState() => _BuatKelasScreenState();
}

class _BuatKelasScreenState extends State<BuatKelasScreen> {
  final _formKey = GlobalKey<FormState>();
  final KelasService _kelasService = KelasService();

  late final TextEditingController _namaMataKuliahController;
  late final TextEditingController _kodeMataKuliahController;
  late final TextEditingController _jamMulaiController;
  late final TextEditingController _jamSelesaiController;

  late String _selectedHari;
  bool _isLoading = false;

  final List<String> _hariList = [
    'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'
  ];

  bool get _modeEdit => widget.kelas != null;

  @override
  void initState() {
    super.initState();
    // Kalau mode edit, isi form dengan data kelas yang ada
    final k = widget.kelas;
    _namaMataKuliahController =
        TextEditingController(text: k?.namaMataKuliah ?? '');
    _kodeMataKuliahController =
        TextEditingController(text: k?.kodeMataKuliah ?? '');
    _jamMulaiController = TextEditingController(text: k?.jamMulai ?? '');
    _jamSelesaiController = TextEditingController(text: k?.jamSelesai ?? '');
    _selectedHari = k?.hari ?? 'Senin';
  }

  Future<void> _handleSimpan() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      if (_modeEdit) {
        await _kelasService.updateKelas(
          kelasId: widget.kelas!.id,
          namaMataKuliah: _namaMataKuliahController.text.trim(),
          kodeMataKuliah: _kodeMataKuliahController.text.trim(),
          hari: _selectedHari,
          jamMulai: _jamMulaiController.text.trim(),
          jamSelesai: _jamSelesaiController.text.trim(),
        );
      } else {
        await _kelasService.buatKelas(
          namaMataKuliah: _namaMataKuliahController.text.trim(),
          kodeMataKuliah: _kodeMataKuliahController.text.trim(),
          dosenId: widget.dosenId,
          hari: _selectedHari,
          jamMulai: _jamMulaiController.text.trim(),
          jamSelesai: _jamSelesaiController.text.trim(),
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              _modeEdit ? 'Kelas berhasil diperbarui!' : 'Kelas berhasil dibuat!'),
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan kelas: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _namaMataKuliahController.dispose();
    _kodeMataKuliahController.dispose();
    _jamMulaiController.dispose();
    _jamSelesaiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_modeEdit ? 'Edit Kelas' : 'Buat Kelas Baru')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _namaMataKuliahController,
                decoration: const InputDecoration(
                  labelText: 'Nama Mata Kuliah',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _kodeMataKuliahController,
                decoration: const InputDecoration(
                  labelText: 'Kode Mata Kuliah',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedHari,
                decoration: const InputDecoration(
                  labelText: 'Hari',
                  border: OutlineInputBorder(),
                ),
                items: _hariList
                    .map((hari) =>
                        DropdownMenuItem(value: hari, child: Text(hari)))
                    .toList(),
                onChanged: (value) {
                  setState(() => _selectedHari = value!);
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _jamMulaiController,
                      decoration: const InputDecoration(
                        labelText: 'Jam Mulai',
                        hintText: '08:00',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Wajib diisi' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _jamSelesaiController,
                      decoration: const InputDecoration(
                        labelText: 'Jam Selesai',
                        hintText: '10:30',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Wajib diisi' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _handleSimpan,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(_modeEdit ? 'Simpan Perubahan' : 'Simpan Kelas'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}