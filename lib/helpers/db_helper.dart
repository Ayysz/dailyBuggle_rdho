import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/berita_model.dart';
import '../models/user_model.dart';

/// Pengelola database SQLite lokal menggunakan pola Singleton.
class DbHelper {
  static final DbHelper instance = DbHelper._init();
  static Database? _database;

  DbHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('ridho_apps.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // 1. Tabel pengguna untuk autentikasi Login & Registrasi
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        username TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');

    // 2. Tabel berita untuk tampilan Beranda, Detail, Favorit, dan CRUD
    await db.execute('''
      CREATE TABLE berita (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        judul TEXT NOT NULL,
        kategori TEXT NOT NULL,
        penulis TEXT NOT NULL,
        tanggal TEXT NOT NULL,
        isi TEXT NOT NULL,
        gambar TEXT NOT NULL,
        is_favorit INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Seed 1 akun demo agar mudah diuji saat UTS
    await db.insert('users', {
      'nama': 'Muhamad Ridho',
      'username': 'ridho',
      'password': '123456',
    });

    // Seed 4 berita awal menggunakan aset gambar lokal assets/images/
    final seedBerita = [
      const BeritaModel(
        judul: 'Unpam Buka Laboratorium Mobile Programming Baru',
        kategori: 'Kampus',
        penulis: 'Redaksi Kampus',
        tanggal: '21 Okt 2026',
        isi:
            'Universitas Pamulang resmi membuka laboratorium praktikum Mobile Programming untuk mendukung pembelajaran pengembangan aplikasi Android dan Flutter bagi mahasiswa Sistem Informasi.\n\nRuang praktikum dilengkapi perangkat pengujian langsung sehingga mahasiswa dapat mempraktikkan pembuatan antarmuka, manajemen state, serta integrasi database lokal SQLite secara mandiri.',
        gambar: 'assets/images/berita_kampus.png',
        isFavorit: false,
      ),
      const BeritaModel(
        judul: 'Tips Belajar SQLite Offline di Flutter untuk Pemula',
        kategori: 'Teknologi',
        penulis: 'Tim Pengajar SI',
        tanggal: '19 Okt 2026',
        isi:
            'Menyimpan data lokal di aplikasi mobile menjadi langkah dasar sebelum terhubung ke server. Dengan package sqflite dan path, aplikasi Flutter dapat menjalankan proses Create, Read, Update, dan Delete secara penuh tanpa koneksi internet.\n\nGunakan pola Singleton pada DbHelper agar koneksi database tetap aman dan hemat memori.',
        gambar: 'assets/images/berita_teknologi.png',
        isFavorit: true,
      ),
      const BeritaModel(
        judul: 'Mahasiswa SI Raih Juara Lomba Aplikasi Mobile Kampus',
        kategori: 'Prestasi',
        penulis: 'Humas FIKOM',
        tanggal: '15 Okt 2026',
        isi:
            'Tim mahasiswa Program Studi Sistem Informasi berhasil meraih juara pertama dalam kompetisi pengembangan aplikasi mobile tingkat kampus.\n\nAplikasi yang dibuat dinilai unggul pada kerapian tata letak Material 3, kemudahan navigasi, dan keandalan penyimpanan lokal.',
        gambar: 'assets/images/berita_prestasi.png',
        isFavorit: false,
      ),
      const BeritaModel(
        judul: 'Mengenal StatefulWidget dan Navigasi Halaman di Flutter',
        kategori: 'Teknologi',
        penulis: 'Muhamad Ridho',
        tanggal: '12 Okt 2026',
        isi:
            'StatefulWidget memungkinkan tampilan layar berubah secara dinamis saat pengguna berinteraksi, misalnya saat menyaring kategori berita atau memperbarui data CRUD.\n\nPerpindahan ke halaman detail dapat dilakukan secara ringkas menggunakan Navigator.push dan MaterialPageRoute.',
        gambar: 'assets/images/berita_mobile.png',
        isFavorit: false,
      ),
    ];

    for (final item in seedBerita) {
      await db.insert('berita', item.toMap()..remove('id'));
    }
  }

  // ==================== AUTH (USERS) ====================

  Future<int> registerUser(UserModel user) async {
    final db = await instance.database;
    final existing = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [user.username],
    );

    if (existing.isNotEmpty) {
      throw Exception('Username "${user.username}" sudah terdaftar.');
    }

    return db.insert('users', user.toMap()..remove('id'));
  }

  Future<UserModel?> loginUser(String username, String password) async {
    final db = await instance.database;
    final rows = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );

    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  // ==================== CRUD BERITA ====================

  Future<List<BeritaModel>> getAllBerita() async {
    final db = await instance.database;
    final rows = await db.query('berita', orderBy: 'id DESC');
    return rows.map(BeritaModel.fromMap).toList();
  }

  Future<int> insertBerita(BeritaModel berita) async {
    final db = await instance.database;
    return db.insert('berita', berita.toMap()..remove('id'));
  }

  Future<int> updateBerita(BeritaModel berita) async {
    final db = await instance.database;
    return db.update(
      'berita',
      berita.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [berita.id],
    );
  }

  Future<int> deleteBerita(int id) async {
    final db = await instance.database;
    return db.delete(
      'berita',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> toggleFavorit(int id, bool isFavorit) async {
    final db = await instance.database;
    return db.update(
      'berita',
      {'is_favorit': isFavorit ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
