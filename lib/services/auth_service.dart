// Lokasi: lib/services/auth_service.dart
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart'; // Tambahkan ini untuk debugPrint
import 'user_session.dart';

class AuthService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://dummyjson.com',
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 3),
    ),
  );

  Future<bool> login(String username, String password) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {'username': username, 'password': password},
      );

      if (response.statusCode == 200) {
        UserSession().saveUser(response.data);
        return true;
      }
      return false;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        // Diganti menggunakan debugPrint agar sesuai dengan kaidah clean code
        debugPrint("Unauthorized: Kredensial salah.");
      }
      return false;
    }
  }
}
