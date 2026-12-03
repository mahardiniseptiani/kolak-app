import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/item.dart';

/// Hasil satu halaman daftar barang.
class ItemPage {
  final List<Item> items;
  final int currentPage;
  final int lastPage;
  final int total;

  ItemPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  bool get hasMore => currentPage < lastPage;
}

class ItemService {
  static const _headers = {'Accept': 'application/json'};
  static const _timeout = Duration(seconds: 15);

  /// GET /items dengan pencarian, filter, sortir, dan halaman.
  Future<ItemPage> fetchItems({
    String? query,
    int? categoryId,
    String? sort, // 'termurah' atau 'terbaru'
    int page = 1,
    int perPage = 10,
  }) async {
    final params = <String, String>{
      'page': '$page',
      'per_page': '$perPage',
    };
    if (query != null && query.trim().isNotEmpty) {
      params['q'] = query.trim();
    }
    if (categoryId != null) {
      params['category_id'] = '$categoryId';
    }
    if (sort != null) {
      params['sort'] = sort;
    }

    final uri =
        Uri.parse('${ApiConfig.baseUrl}/items').replace(queryParameters: params);

    final response =
        await http.get(uri, headers: _headers).timeout(_timeout);

    if (response.statusCode != 200) {
      throw Exception('Gagal memuat barang (kode ${response.statusCode})');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final data = json['data'] as Map<String, dynamic>;
    final list = (data['data'] as List?) ?? [];

    return ItemPage(
      items: list
          .map((e) => Item.fromJson(e as Map<String, dynamic>))
          .toList(),
      currentPage: (data['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (data['last_page'] as num?)?.toInt() ?? 1,
      total: (data['total'] as num?)?.toInt() ?? 0,
    );
  }
  
    /// GET /items/{id}: detail satu barang.
  Future<Item> fetchItem(int id) async {
    final response = await http
        .get(Uri.parse('${ApiConfig.baseUrl}/items/$id'), headers: _headers)
        .timeout(_timeout);

    if (response.statusCode == 404) {
      throw Exception('Barang tidak ditemukan');
    }
    if (response.statusCode != 200) {
      throw Exception('Gagal memuat detail (kode ${response.statusCode})');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return Item.fromJson(json['data'] as Map<String, dynamic>);
  }

  /// GET /categories.
  Future<List<ItemCategory>> fetchCategories() async {
    final response = await http
        .get(Uri.parse('${ApiConfig.baseUrl}/categories'), headers: _headers)
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw Exception('Gagal memuat kategori (kode ${response.statusCode})');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final list = (json['data'] as List?) ?? [];

    return list
        .map((e) => ItemCategory.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}