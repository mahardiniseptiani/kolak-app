import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/order.dart';
import 'auth_service.dart';

/// Hasil aksi pesanan (ajukan, terima, tolak, batalkan, selesai).
class OrderResult {
  final bool success;
  final String message;

  OrderResult({required this.success, required this.message});
}

class OrderService {
  static const _timeout = Duration(seconds: 20);

  Future<Map<String, String>?> _headers() async {
    final token = await AuthService().getToken();
    if (token == null || token.isEmpty) return null;
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  /// Ambil pesan dari respons server (mendukung 'message' dan 'errors').
  String _message(http.Response response, String fallback) {
    try {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      String message = json['message'] as String? ?? fallback;
      final errors = json['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) {
          message = first.first.toString();
        }
      }
      return message;
    } catch (_) {
      return fallback;
    }
  }

  /// GET /orders?role=buyer atau role=seller.
  Future<List<Order>> fetchOrders(String role) async {
    final headers = await _headers();
    if (headers == null) {
      throw Exception('Kamu belum login. Silakan masuk dulu.');
    }

    final http.Response response;
    try {
      response = await http
          .get(Uri.parse('${ApiConfig.baseUrl}/orders?role=$role'),
              headers: headers)
          .timeout(_timeout);
    } catch (_) {
      throw Exception('Tidak dapat terhubung ke server.');
    }

    if (response.statusCode == 401) {
      throw Exception('Sesi login berakhir. Silakan masuk lagi.');
    }
    if (response.statusCode != 200) {
      throw Exception('Gagal memuat pesanan (kode ${response.statusCode})');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final list = (json['data'] as List?) ?? [];
    return list
        .map((e) => Order.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// POST /items/{id}/order: pembeli mengajukan pesanan.
  Future<OrderResult> createOrder(int itemId, {String? note}) async {
    final body = <String, dynamic>{};
    if (note != null && note.trim().isNotEmpty) body['note'] = note.trim();
    return _send('POST', '/items/$itemId/order', body: body);
  }

  Future<OrderResult> accept(int orderId) =>
      _send('PUT', '/orders/$orderId/accept');

  Future<OrderResult> reject(int orderId) =>
      _send('PUT', '/orders/$orderId/reject');

  Future<OrderResult> cancel(int orderId) =>
      _send('PUT', '/orders/$orderId/cancel');

  Future<OrderResult> complete(int orderId) =>
      _send('PUT', '/orders/$orderId/complete');

  Future<OrderResult> _send(String method, String path,
      {Map<String, dynamic>? body}) async {
    final headers = await _headers();
    if (headers == null) {
      return OrderResult(
        success: false,
        message: 'Kamu belum login. Silakan masuk dulu.',
      );
    }

    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}$path');
      final http.Response response;
      if (method == 'POST') {
        response = await http
            .post(uri, headers: headers, body: jsonEncode(body ?? {}))
            .timeout(_timeout);
      } else {
        response = await http.put(uri, headers: headers).timeout(_timeout);
      }

      if (response.statusCode == 401) {
        return OrderResult(
          success: false,
          message: 'Sesi login berakhir. Silakan masuk lagi.',
        );
      }

      final ok = response.statusCode == 200 || response.statusCode == 201;
      return OrderResult(
        success: ok,
        message: _message(
          response,
          ok ? 'Berhasil' : 'Gagal (kode ${response.statusCode})',
        ),
      );
    } catch (_) {
      return OrderResult(
        success: false,
        message: 'Tidak dapat terhubung ke server. Periksa koneksi.',
      );
    }
  }
}