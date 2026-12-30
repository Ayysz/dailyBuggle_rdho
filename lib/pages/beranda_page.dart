import 'package:flutter/material.dart';

import '../models/berita_model.dart';
import '../theme/app_theme.dart';
import 'detail_berita_page.dart';

/// Halaman utama Dashboard / Beranda (wajib StatefulWidget sesuai Soal 3b UTS).
class BerandaPage extends StatefulWidget {
  final String namaPengguna;
  final List<BeritaModel> daftarBerita;
  final bool isLoading;
  final Future<void> Function() onRefresh;
  final VoidCallback onLogout;

  const BerandaPage({
    super.key,
    required this.namaPengguna,
    required this.daftarBerita,
    required this.isLoading,
    required this.onRefresh,
    required this.onLogout,
  });

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  static const List<String> _filters = [
    'Semua',
    'Kampus',
    'Teknologi',
    'Prestasi',
    'Favorit',
  ];

  String _selectedFilter = 'Semua';

  List<BeritaModel> get _filteredBerita {
    if (_selectedFilter == 'Semua') return widget.daftarBerita;
    if (_selectedFilter == 'Favorit') {
      return widget.daftarBerita.where((item) => item.isFavorit).toList();
    }
    return widget.daftarBerita
        .where((item) => item.kategori == _selectedFilter)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredBerita;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ridho_apps'),
        actions: [
          TextButton(
            onPressed: widget.onLogout,
            child: const Text(
              'Keluar',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppTheme.border),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: widget.onRefresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          children: [
            // Sapaan nama pengguna yang sedang login (Soal 3d)
            Text(
              'Halo, ${widget.namaPengguna}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.ink,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Kabar terbaru seputar kampus dan teknologi.',
              style: TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 16),

            // Filter kategori dan favorit
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final filter = _filters[index];
                  final isActive = filter == _selectedFilter;
                  return InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => setState(() => _selectedFilter = filter),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isActive ? AppTheme.ink : AppTheme.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isActive ? AppTheme.ink : AppTheme.border,
                        ),
                      ),
                      child: Text(
                        filter,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              isActive ? FontWeight.w600 : FontWeight.w500,
                          color: isActive
                              ? Colors.white
                              : AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),

            // Daftar berita dengan ListView.builder (Soal 3c)
            if (widget.isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (items.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.border),
                ),
                child: const Text(
                  'Belum ada berita pada kategori ini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final berita = items[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                DetailBeritaPage(berita: berita),
                          ),
                        );
                        await widget.onRefresh();
                      },
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.asset(
                                berita.gambar,
                                height: 132,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              berita.isFavorit
                                  ? '${berita.kategori} · ${berita.tanggal} · Favorit'
                                  : '${berita.kategori} · ${berita.tanggal}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: berita.isFavorit
                                    ? AppTheme.success
                                    : AppTheme.accentNavy,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              berita.judul,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.ink,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              berita.isi.replaceAll('\n', ' '),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppTheme.textSecondary,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
