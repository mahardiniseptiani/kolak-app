import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/item.dart';
import 'auth_service.dart';

/// Dilempar kalau pengguna belum login atau token tidak valid lagi.
class FavoriteAuthException implements Exception {
  final String message;
  FavoriteAuthException(
      [this.message = 'Sesi login berakhir. Silakan masuk lagi.']);

  @override
  String toString() => message;
}

class FavoriteService {
  static const _timeout = Duration(seconds: 15);

  Future<Map<String, String>> _authHeaders() async {
    final token = await AuthService().getToken();
    if (token == null || token.isEmpty) {
      throw FavoriteAuthException('Kamu belum login. Silakan masuk dulu.');
    }
    return {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  /// GET /favorites: daftar barang favorit (terbaru dulu).
  Future<List<Item>> fetchFavorites() async {
    final headers = await _authHeaders();
    final http.Response response;
    try {
      response = await http
          .get(Uri.parse('${ApiConfig.baseUrl}/favorites'), headers: headers)
          .timeout(_timeout);
    } catch (_) {
      throw Exception('Tidak dapat terhubung ke server.');
    }

    if (response.statusCode == 401) throw FavoriteAuthException();
    if (response.statusCode != 200) {
      throw Exception('Gagal memuat favorit (kode ${response.statusCode})');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final list = (json['data'] as List?) ?? [];
    return list
        .map((e) => Item.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Kumpulan id barang yang sudah difavoritkan (untuk status tombol hati).
  Future<Set<int>> fetchFavoriteIds() async {
    final items = await fetchFavorites();
    return items.map((e) => e.id).toSet();
  }

  /// POST /items/{id}/favorite. Kode 409 (sudah ada) dianggap berhasil.
  Future<void> add(int itemId) async {
    final headers = await _authHeaders();
    final http.Response response;
    try {
      response = await http
          .post(Uri.parse('${ApiConfig.baseUrl}/items/$itemId/favorite'),
              headers: headers)
          .timeout(_timeout);
    } catch (_) {
      throw Exception('Tidak dapat terhubung ke server.');
    }

    if (response.statusCode == 401) throw FavoriteAuthException();
    if (response.statusCode == 404) {
      throw Exception('Barang tidak ditemukan.');
    }
    if (response.statusCode != 201 && response.statusCode != 409) {
      throw Exception('Gagal menambah favorit (kode ${response.statusCode})');
    }
  }

  /// DELETE /items/{id}/favorite. Kode 404 dianggap sudah tidak ada di favorit.
  Future<void> remove(int itemId) async {
    final headers = await _authHeaders();
    final http.Response response;
    try {
      response = await http
          .delete(Uri.parse('${ApiConfig.baseUrl}/items/$itemId/favorite'),
              headers: headers)
          .timeout(_timeout);
    } catch (_) {
      throw Exception('Tidak dapat terhubung ke server.');
    }

    if (response.statusCode == 401) throw FavoriteAuthException();
    if (response.statusCode != 200 && response.statusCode != 404) {
      throw Exception('Gagal menghapus favorit (kode ${response.statusCode})');
    }
  }
}