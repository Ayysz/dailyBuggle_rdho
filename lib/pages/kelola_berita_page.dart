import 'package:flutter/material.dart';

import '../helpers/db_helper.dart';
import '../models/berita_model.dart';
import '../theme/app_theme.dart';
import 'form_berita_page.dart';

/// Halaman Setting/Kelola Berita untuk Create, Read, Update, Delete (Soal 4a).
class KelolaBeritaPage extends StatelessWidget {
  final List<BeritaModel> daftarBerita;
  final bool isLoading;
  final Future<void> Function() onDataChanged;

  const KelolaBeritaPage({
    super.key,
    required this.daftarBerita,
    required this.isLoading,
    required this.onDataChanged,
  });

  Future<void> _bukaForm(BuildContext context, [BeritaModel? berita]) async {
    final berhasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => FormBeritaPage(berita: berita),
      ),
    );

    if (berhasil == true) {
      await onDataChanged();
    }
  }

  Future<void> _hapusBerita(BuildContext context, BeritaModel berita) async {
    final disetujui = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        title: const Text(
          'Hapus Berita',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: Text('Yakin ingin menghapus "${berita.judul}"?'),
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
              backgroundColor: AppTheme.error,
              minimumSize: const Size(72, 40),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Ya'),
          ),
        ],
      ),
    );

    if (disetujui != true || berita.id == null) return;

    await DbHelper.instance.deleteBerita(berita.id!);
    await onDataChanged();

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Berita berhasil dihapus'),
        backgroundColor: AppTheme.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Berita'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: ElevatedButton(
                onPressed: () => _bukaForm(context),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(84, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: const Text('Tambah'),
              ),
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppTheme.border),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : daftarBerita.isEmpty
              ? const Center(
                  child: Text(
                    'Belum ada data berita. Tekan Tambah untuk membuat.',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  itemCount: daftarBerita.length,
                  itemBuilder: (context, index) {
                    final berita = daftarBerita[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            berita.judul,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.ink,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${berita.kategori} · ${berita.tanggal} · ${berita.penulis}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              OutlinedButton(
                                onPressed: () => _bukaForm(context, berita),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(76, 36),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                ),
                                child: const Text('Ubah'),
                              ),
                              const SizedBox(width: 10),
                              OutlinedButton(
                                onPressed: () => _hapusBerita(context, berita),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppTheme.error,
                                  side: const BorderSide(color: AppTheme.error),
                                  minimumSize: const Size(76, 36),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                ),
                                child: const Text('Hapus'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
