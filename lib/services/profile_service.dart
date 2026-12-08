import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../config/api_config.dart';
import '../models/user.dart';
import 'auth_service.dart';

/// Hasil pembaruan profil atau foto profil.
class ProfileResult {
  final bool success;
  final String message;
  final User? user;

  ProfileResult({required this.success, required this.message, this.user});
}

class ProfileService {
  static const _timeout = Duration(seconds: 30);

  Future<String?> _token() async {
    final token = await AuthService().getToken();
    if (token == null || token.isEmpty) return null;
    return token;
  }

  /// Ambil pesan error pertama dari respons 422 (pesan ada di 'data').
  String _errorMessage(http.Response response, String fallback) {
    try {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      String message = json['message'] as String? ?? fallback;
      final data = json['data'];
      if (data is Map && data.isNotEmpty) {
        final first = data.values.first;
        if (first is List && first.isNotEmpty) {
          message = first.first.toString();
        }
      }
      return message;
    } catch (_) {
      return fallback;
    }
  }

  /// PUT /profile: ubah nama, nomor HP, kampus, area kos.
  Future<ProfileResult> updateProfile({
    required String name,
    required String phone,
    required String campus,
    required String boardingArea,
  }) async {
    final token = await _token();
    if (token == null) {
      return ProfileResult(
        success: false,
        message: 'Kamu belum login. Silakan masuk dulu.',
      );
    }

    try {
      final response = await http
          .put(
            Uri.parse('${ApiConfig.baseUrl}/profile'),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'name': name,
              'phone': phone,
              'campus': campus,
              'boarding_area': boardingArea,
            }),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return ProfileResult(
          success: true,
          message: json['message'] as String? ?? 'Profil berhasil diperbarui',
          user: User.fromJson(json['data'] as Map<String, dynamic>),
        );
      }
      if (response.statusCode == 401) {
        return ProfileResult(
          success: false,
          message: 'Sesi login berakhir. Silakan masuk lagi.',
        );
      }
      return ProfileResult(
        success: false,
        message: _errorMessage(
            response, 'Gagal menyimpan profil (kode ${response.statusCode})'),
      );
    } catch (_) {
      return ProfileResult(
        success: false,
        message: 'Tidak dapat terhubung ke server. Periksa koneksi.',
      );
    }
  }

  /// POST /profile/photo (form-data, field 'photo').
  Future<ProfileResult> uploadPhoto(XFile image) async {
    final token = await _token();
    if (token == null) {
      return ProfileResult(
        success: false,
        message: 'Kamu belum login. Silakan masuk dulu.',
      );
    }

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.baseUrl}/profile/photo'),
      );
      request.headers['Accept'] = 'application/json';
      request.headers['Authorization'] = 'Bearer $token';

      final bytes = await image.readAsBytes();
      request.files.add(
        http.MultipartFile.fromBytes('photo', bytes, filename: image.name),
      );

      final streamed = await request.send().timeout(_timeout);
      final response = await http.Response.fromStream(streamed);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final data = json['data'] as Map<String, dynamic>;
        return ProfileResult(
          success: true,
          message: json['message'] as String? ?? 'Foto profil berhasil diunggah',
          user: User.fromJson(data['user'] as Map<String, dynamic>),
        );
      }
      if (response.statusCode == 401) {
        return ProfileResult(
          success: false,
          message: 'Sesi login berakhir. Silakan masuk lagi.',
        );
      }
      return ProfileResult(
        success: false,
        message: _errorMessage(
            response, 'Gagal mengunggah foto (kode ${response.statusCode})'),
      );
    } catch (_) {
      return ProfileResult(
        success: false,
        message: 'Tidak dapat terhubung ke server. Periksa koneksi.',
      );
    }
  }
}