import 'package:flutter/material.dart';

import '../helpers/db_helper.dart';
import '../models/berita_model.dart';
import '../theme/app_theme.dart';

/// Halaman Form untuk Create (Tambah) dan Update (Ubah) berita di SQLite.
class FormBeritaPage extends StatefulWidget {
  final BeritaModel? berita;

  const FormBeritaPage({super.key, this.berita});

  @override
  State<FormBeritaPage> createState() => _FormBeritaPageState();
}

class _FormBeritaPageState extends State<FormBeritaPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judulController;
  late final TextEditingController _penulisController;
  late final TextEditingController _tanggalController;
  late final TextEditingController _isiController;

  late String _selectedKategori;
  late String _selectedGambar;
  bool _isSaving = false;

  bool get _isEditMode => widget.berita != null;

  @override
  void initState() {
    super.initState();
    final item = widget.berita;
    _judulController = TextEditingController(text: item?.judul ?? '');
    _penulisController =
        TextEditingController(text: item?.penulis ?? 'Redaksi Kampus');
    _tanggalController =
        TextEditingController(text: item?.tanggal ?? '21 Okt 2026');
    _isiController = TextEditingController(text: item?.isi ?? '');
    _selectedKategori = item?.kategori ?? BeritaModel.daftarKategori.first;
    _selectedGambar = item?.gambar ?? BeritaModel.presetGambar.keys.first;
  }

  @override
  void dispose() {
    _judulController.dispose();
    _penulisController.dispose();
    _tanggalController.dispose();
    _isiController.dispose();
    super.dispose();
  }

  Future<void> _simpanBerita() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final data = BeritaModel(
        id: widget.berita?.id,
        judul: _judulController.text.trim(),
        kategori: _selectedKategori,
        penulis: _penulisController.text.trim(),
        tanggal: _tanggalController.text.trim(),
        isi: _isiController.text.trim(),
        gambar: _selectedGambar,
        isFavorit: widget.berita?.isFavorit ?? false,
      );

      if (_isEditMode) {
        await DbHelper.instance.updateBerita(data);
      } else {
        await DbHelper.instance.insertBerita(data);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditMode
                ? 'Berita berhasil diperbarui'
                : 'Berita baru berhasil ditambahkan',
          ),
          backgroundColor: AppTheme.success,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan berita: $e'),
          backgroundColor: AppTheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Ubah Berita' : 'Tambah Berita'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppTheme.border),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Judul Berita',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _judulController,
                  decoration: const InputDecoration(
                    hintText: 'Masukkan judul berita',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Judul berita tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                const Text(
                  'Kategori',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _selectedKategori,
                  items: BeritaModel.daftarKategori
                      .map(
                        (kat) => DropdownMenuItem(
                          value: kat,
                          child: Text(kat),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedKategori = value);
                    }
                  },
                ),
                const SizedBox(height: 14),

                const Text(
                  'Penulis',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _penulisController,
                  decoration: const InputDecoration(
                    hintText: 'Nama penulis / redaksi',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Penulis tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                const Text(
                  'Tanggal Terbit',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _tanggalController,
                  decoration: const InputDecoration(
                    hintText: 'Contoh: 21 Okt 2026',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Tanggal tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                const Text(
                  'Gambar Lokal (assets/images/)',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _selectedGambar,
                  items: BeritaModel.presetGambar.entries
                      .map(
                        (entry) => DropdownMenuItem(
                          value: entry.key,
                          child: Text(entry.value),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedGambar = value);
                    }
                  },
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    _selectedGambar,
                    height: 112,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 14),

                const Text(
                  'Isi Berita',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _isiController,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    hintText: 'Tulis isi berita secara lengkap',
                    alignLabelWithHint: true,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Isi berita tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 22),

                ElevatedButton(
                  onPressed: _isSaving ? null : _simpanBerita,
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          _isEditMode ? 'Perbarui Berita' : 'Simpan Berita',
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
