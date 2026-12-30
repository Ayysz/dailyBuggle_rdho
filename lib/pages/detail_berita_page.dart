import 'package:flutter/material.dart';

import '../helpers/db_helper.dart';
import '../models/berita_model.dart';
import '../theme/app_theme.dart';

/// Halaman Detail Berita (diakses via Navigator.push, Soal 4b-4d UTS).
class DetailBeritaPage extends StatefulWidget {
  final BeritaModel berita;

  const DetailBeritaPage({super.key, required this.berita});

  @override
  State<DetailBeritaPage> createState() => _DetailBeritaPageState();
}

class _DetailBeritaPageState extends State<DetailBeritaPage> {
  late bool _isFavorit;

  @override
  void initState() {
    super.initState();
    _isFavorit = widget.berita.isFavorit;
  }

  /// Menampilkan AlertDialog konfirmasi Ya/Batal lalu SnackBar sukses (Soal 4d).
  Future<void> _konfirmasiFavorit() async {
    final targetFavorit = !_isFavorit;
    final pesanDialog = targetFavorit
        ? 'Yakin ingin menambahkan ke favorit?'
        : 'Yakin ingin menghapus dari favorit?';

    final disetujui = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        title: const Text(
          'Konfirmasi',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: Text(pesanDialog),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(72, 40),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Ya'),
          ),
        ],
      ),
    );

    if (disetujui != true) return;

    if (widget.berita.id != null) {
      await DbHelper.instance.toggleFavorit(widget.berita.id!, targetFavorit);
    }

    if (!mounted) return;

    setState(() => _isFavorit = targetFavorit);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          targetFavorit
              ? 'Berita berhasil ditambahkan ke favorit'
              : 'Berita dihapus dari daftar favorit',
        ),
        backgroundColor: AppTheme.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final berita = widget.berita;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Berita'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppTheme.border),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                berita.gambar,
                height: 196,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '${berita.kategori} · ${berita.tanggal}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.accentNavy,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              berita.judul,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppTheme.ink,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Oleh ${berita.penulis}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppTheme.textMuted,
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Divider(height: 1, color: AppTheme.border),
            ),
            Text(
              berita.isi,
              style: const TextStyle(
                fontSize: 15,
                color: AppTheme.textSecondary,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        decoration: const BoxDecoration(
          color: AppTheme.surface,
          border: Border(top: BorderSide(color: AppTheme.border)),
        ),
        child: ElevatedButton(
          onPressed: _konfirmasiFavorit,
          style: ElevatedButton.styleFrom(
            backgroundColor: _isFavorit ? AppTheme.accentNavy : AppTheme.ink,
          ),
          child: Text(
            _isFavorit ? 'Hapus dari Favorit' : 'Tambah ke Favorit',
          ),
        ),
      ),
    );
  }
}
