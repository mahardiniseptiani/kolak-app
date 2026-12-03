import '../config/api_config.dart';
int _toInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v?.toString() ?? '') ?? 0;
}

class ItemImage {
  final int id;
  final String url;

  ItemImage({required this.id, required this.url});

  factory ItemImage.fromJson(Map<String, dynamic> json) {
    // Server mengirim path seperti "items/abc.jpg". Foto diambil lewat
    // /api/media/... supaya ikut aturan CORS (agar tampil juga di Chrome).
    final path = (json['path'] ?? '').toString();
    final url = path.isEmpty
        ? (json['url'] ?? '').toString()
        : '${ApiConfig.baseUrl}/media/$path';

    return ItemImage(
      id: _toInt(json['id']),
      url: url,
    );
  }
}

class ItemCategory {
  final int id;
  final String name;

  ItemCategory({required this.id, required this.name});

  factory ItemCategory.fromJson(Map<String, dynamic> json) {
    return ItemCategory(
      id: _toInt(json['id']),
      name: (json['name'] ?? '').toString(),
    );
  }
}

class ItemSeller {
  final int id;
  final String name;
  final String? campus;
  final String? boardingArea;
  final String? phone;
  final String? photo;

  ItemSeller({
    required this.id,
    required this.name,
    this.campus,
    this.boardingArea,
    this.phone,
    this.photo,
  });

  factory ItemSeller.fromJson(Map<String, dynamic> json) {
    return ItemSeller(
      id: _toInt(json['id']),
      name: (json['name'] ?? '').toString(),
      campus: json['campus']?.toString(),
      boardingArea: json['boarding_area']?.toString(),
      phone: json['phone']?.toString(),
      photo: json['photo']?.toString(),
    );
  }
}

class Item {
  final int id;
  final String title;
  final String description;
  final int price;
  final String condition;
  final String status;
  final String? area;
  final List<ItemImage> images;
  final ItemCategory? category;
  final ItemSeller? seller;

  Item({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.condition,
    required this.status,
    this.area,
    this.images = const [],
    this.category,
    this.seller,
  });

  /// URL foto pertama, atau null kalau barang belum punya foto.
  String? get firstImageUrl => images.isEmpty ? null : images.first.url;

  /// Label kondisi yang enak dibaca.
  String get conditionLabel {
    switch (condition) {
      case 'seperti_baru':
        return 'Seperti baru';
      case 'baik':
        return 'Baik';
      case 'layak_pakai':
        return 'Layak pakai';
      default:
        return condition;
    }
  }

  factory Item.fromJson(Map<String, dynamic> json) {
    final imgs = (json['images'] as List?) ?? [];
    return Item(
      id: _toInt(json['id']),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      price: _toInt(json['price']),
      condition: (json['condition'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      area: json['area']?.toString(),
      images: imgs
          .map((e) => ItemImage.fromJson(e as Map<String, dynamic>))
          .toList(),
      category: json['category'] is Map<String, dynamic>
          ? ItemCategory.fromJson(json['category'] as Map<String, dynamic>)
          : null,
      seller: json['seller'] is Map<String, dynamic>
          ? ItemSeller.fromJson(json['seller'] as Map<String, dynamic>)
          : null,
    );
  }
}