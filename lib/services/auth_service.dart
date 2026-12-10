import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/user.dart';

class AuthResult {
  final bool success;
  final String message;
  final User? user;

  AuthResult({required this.success, required this.message, this.user});
}

class AuthService {
  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'auth_token';

  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  Future<AuthResult> login(String email, String password) {
    return _send('/login', {'email': email, 'password': password});
  }

  Future<AuthResult> register(String name, String email, String password) {
    return _send(
        '/register', {'name': name, 'email': email, 'password': password});
  }

  Future<AuthResult> _send(String path, Map<String, dynamic> body) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}$path'),
            headers: _headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));

      final json = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200 || response.statusCode == 201) {
        await _storage.write(key: _tokenKey, value: json['token'] as String);
        return AuthResult(
          success: true,
          message: json['message'] as String? ?? 'Berhasil',
          user: User.fromJson(json['user'] as Map<String, dynamic>),
        );
      }

      // Error validasi (422): ambil pesan pertama dari 'errors' kalau ada
      String message = json['message'] as String? ?? 'Terjadi kesalahan';
      final errors = json['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) {
          message = first.first.toString();
        }
      }
      return AuthResult(success: false, message: message);
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'Tidak dapat terhubung ke server. Periksa koneksi Wi-Fi.',
      );
    }
  }

  Future<String?> getToken() => _storage.read(key: _tokenKey);

    Future<void> logout() async {
    try {
      final token = await getToken();
      if (token != null) {
        await http.post(
          Uri.parse('${ApiConfig.baseUrl}/logout'),
          headers: {..._headers, 'Authorization': 'Bearer $token'},
        ).timeout(const Duration(seconds: 10));
      }
    } catch (_) {
      // Server tidak terjangkau: tetap lanjut hapus token lokal.
    } finally {
      await _storage.delete(key: _tokenKey);
    }
  }
}