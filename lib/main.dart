import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth/login_page.dart';
import 'navbar.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  // Wajib dipanggil sebelum operasi async (SQLite & SharedPreferences)
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
  final nama = prefs.getString('nama') ?? 'Muhamad Ridho';

  runApp(RidhoApps(isLoggedIn: isLoggedIn, namaPengguna: nama));
}

class RidhoApps extends StatelessWidget {
  final bool isLoggedIn;
  final String namaPengguna;

  const RidhoApps({
    super.key,
    required this.isLoggedIn,
    required this.namaPengguna,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ridho_apps',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: isLoggedIn
          ? Navbar(namaPengguna: namaPengguna)
          : const LoginPage(),
    );
  }
}
