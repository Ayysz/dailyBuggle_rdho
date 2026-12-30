/// Model data pengguna untuk tabel SQLite `users`.
class UserModel {
  final int? id;
  final String nama;
  final String username;
  final String password;

  const UserModel({
    this.id,
    required this.nama,
    required this.username,
    required this.password,
  });

  // Konversi objek UserModel ke Map untuk INSERT/UPDATE SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'username': username,
      'password': password,
    };
  }

  // Konversi baris Map SQLite menjadi objek UserModel
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int?,
      nama: map['nama'] as String,
      username: map['username'] as String,
      password: map['password'] as String,
    );
  }
}
