import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth/login_page.dart';
import 'helpers/db_helper.dart';
import 'models/berita_model.dart';
import 'pages/beranda_page.dart';
import 'pages/kelola_berita_page.dart';
import 'theme/app_theme.dart';

/// Navigasi utama 2 tab (Beranda & Kelola) menggunakan IndexedStack.
class Navbar extends StatefulWidget {
  final String namaPengguna;

  const Navbar({super.key, required this.namaPengguna});

  @override
  State<Navbar> createState() => _NavbarState();
}

class _NavbarState extends State<Navbar> {
  int _selectedIndex = 0;
  List<BeritaModel> _daftarBerita = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _muatBerita();
  }

  Future<void> _muatBerita() async {
    setState(() => _isLoading = true);
    final data = await DbHelper.instance.getAllBerita();
    if (!mounted) return;
    setState(() {
      _daftarBerita = data;
      _isLoading = false;
    });
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      BerandaPage(
        namaPengguna: widget.namaPengguna,
        daftarBerita: _daftarBerita,
        isLoading: _isLoading,
        onRefresh: _muatBerita,
        onLogout: _logout,
      ),
      KelolaBeritaPage(
        daftarBerita: _daftarBerita,
        isLoading: _isLoading,
        onDataChanged: _muatBerita,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppTheme.border)),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          backgroundColor: AppTheme.surface,
          selectedItemColor: AppTheme.accentNavy,
          unselectedItemColor: AppTheme.textMuted,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.article_outlined),
              activeIcon: Icon(Icons.article),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.tune_outlined),
              activeIcon: Icon(Icons.tune),
              label: 'Kelola',
            ),
          ],
        ),
      ),
    );
  }
}
