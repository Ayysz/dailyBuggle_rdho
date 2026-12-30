/// Model data berita untuk tabel SQLite `berita`.
class BeritaModel {
  final int? id;
  final String judul;
  final String kategori;
  final String penulis;
  final String tanggal;
  final String isi;
  final String gambar;
  final bool isFavorit;

  const BeritaModel({
    this.id,
    required this.judul,
    required this.kategori,
    required this.penulis,
    required this.tanggal,
    required this.isi,
    required this.gambar,
    this.isFavorit = false,
  });

  /// Daftar kategori berita yang didukung.
  static const List<String> daftarKategori = [
    'Kampus',
    'Teknologi',
    'Prestasi',
  ];

  /// Daftar preset aset gambar lokal (folder assets/images/).
  static const Map<String, String> presetGambar = {
    'assets/images/berita_kampus.png': 'Banner Kampus',
    'assets/images/berita_teknologi.png': 'Banner Teknologi',
    'assets/images/berita_prestasi.png': 'Banner Prestasi',
    'assets/images/berita_mobile.png': 'Banner Mobile UI',
  };

  BeritaModel copyWith({
    int? id,
    String? judul,
    String? kategori,
    String? penulis,
    String? tanggal,
    String? isi,
    String? gambar,
    bool? isFavorit,
  }) {
    return BeritaModel(
      id: id ?? this.id,
      judul: judul ?? this.judul,
      kategori: kategori ?? this.kategori,
      penulis: penulis ?? this.penulis,
      tanggal: tanggal ?? this.tanggal,
      isi: isi ?? this.isi,
      gambar: gambar ?? this.gambar,
      isFavorit: isFavorit ?? this.isFavorit,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'judul': judul,
      'kategori': kategori,
      'penulis': penulis,
      'tanggal': tanggal,
      'isi': isi,
      'gambar': gambar,
      'is_favorit': isFavorit ? 1 : 0,
    };
  }

  factory BeritaModel.fromMap(Map<String, dynamic> map) {
    return BeritaModel(
      id: map['id'] as int?,
      judul: map['judul'] as String,
      kategori: map['kategori'] as String,
      penulis: map['penulis'] as String,
      tanggal: map['tanggal'] as String,
      isi: map['isi'] as String,
      gambar: map['gambar'] as String,
      isFavorit: (map['is_favorit'] as int? ?? 0) == 1,
    );
  }
}
