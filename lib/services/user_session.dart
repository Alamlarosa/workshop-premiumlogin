// Lokasi: lib/services/user_session.dart

class UserSession {
  // Pola Singleton: Hanya ada satu instance untuk seluruh aplikasi
  static final UserSession _instance = UserSession._internal();

  factory UserSession() {
    return _instance;
  }

  UserSession._internal();

  // Memori Global: Tempat menyimpan data dari API
  Map<String, dynamic>? userData;

  // Fungsi untuk menyimpan data setelah login berhasil
  void saveUser(Map<String, dynamic> data) {
    userData = data;
  }

  // Fungsi untuk menghapus data saat logout
  void clearSession() {
    userData = null;
  }
}
