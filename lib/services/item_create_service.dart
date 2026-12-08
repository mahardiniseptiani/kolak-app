import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../config/api_config.dart';
import 'auth_service.dart';

/// Hasil pengiriman barang baru.
class CreateItemResult {
  final bool success;
  final String message;

  CreateItemResult({required this.success, required this.message});
}

class ItemCreateService {
  static const _timeout = Duration(seconds: 60);

  /// POST /items (form-data) dengan 1 sampai 5 foto.
  Future<CreateItemResult> createItem({
    required int categoryId,
    required String title,
    required String description,
    required int price,
    required String condition,
    String? area,
    required List<XFile> images,
  }) async {
    final token = await AuthService().getToken();
    if (token == null || token.isEmpty) {
      return CreateItemResult(
        success: false,
        message: 'Kamu belum login. Silakan masuk dulu.',
      );
    }

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.baseUrl}/items'),
      );
      request.headers['Accept'] = 'application/json';
      request.headers['Authorization'] = 'Bearer $token';

      request.fields['category_id'] = '$categoryId';
      request.fields['title'] = title;
      request.fields['description'] = description;
      request.fields['price'] = '$price';
      request.fields['condition'] = condition;
      if (area != null && area.trim().isNotEmpty) {
        request.fields['area'] = area.trim();
      }

      for (final image in images) {
        final bytes = await image.readAsBytes();
        request.files.add(
          http.MultipartFile.fromBytes(
            'images[]',
            bytes,
            filename: image.name,
          ),
        );
      }

      final streamed = await request.send().timeout(_timeout);
      final response = await http.Response.fromStream(streamed);

      if (response.statusCode == 201) {
        return CreateItemResult(
          success: true,
          message: 'Barang berhasil ditambahkan',
        );
      }

      if (response.statusCode == 401) {
        return CreateItemResult(
          success: false,
          message: 'Sesi login berakhir. Silakan masuk lagi.',
        );
      }

      // Error validasi (422): ambil pesan pertama dari 'errors' kalau ada.
      String message = 'Gagal menambahkan barang (kode ${response.statusCode})';
      try {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        message = json['message'] as String? ?? message;
        final errors = json['errors'];
        if (errors is Map && errors.isNotEmpty) {
          final first = errors.values.first;
          if (first is List && first.isNotEmpty) {
            message = first.first.toString();
          }
        }
      } catch (_) {}
      return CreateItemResult(success: false, message: message);
    } catch (_) {
      return CreateItemResult(
        success: false,
        message: 'Tidak dapat terhubung ke server. Periksa koneksi.',
      );
    }
  }
}