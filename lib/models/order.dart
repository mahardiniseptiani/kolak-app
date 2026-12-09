import 'item.dart';

int _toInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v?.toString() ?? '') ?? 0;
}

/// Pembeli atau penjual pada sebuah pesanan.
class OrderParty {
  final int id;
  final String name;
  final String? phone;

  OrderParty({required this.id, required this.name, this.phone});

  factory OrderParty.fromJson(Map<String, dynamic> json) {
    return OrderParty(
      id: _toInt(json['id']),
      name: (json['name'] ?? '').toString(),
      phone: json['phone']?.toString(),
    );
  }
}

class Order {
  final int id;
  final int price;
  final String status;
  final String? note;
  final Item? item;
  final OrderParty? buyer;
  final OrderParty? seller;

  Order({
    required this.id,
    required this.price,
    required this.status,
    this.note,
    this.item,
    this.buyer,
    this.seller,
  });

  /// Label status yang enak dibaca.
  String get statusLabel {
    switch (status) {
      case 'diajukan':
        return 'Diajukan';
      case 'diproses':
        return 'Dalam proses';
      case 'selesai':
        return 'Selesai';
      case 'ditolak':
        return 'Ditolak';
      case 'dibatalkan':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: _toInt(json['id']),
      price: _toInt(json['price']),
      status: (json['status'] ?? '').toString(),
      note: json['note']?.toString(),
      item: json['item'] is Map<String, dynamic>
          ? Item.fromJson(json['item'] as Map<String, dynamic>)
          : null,
      buyer: json['buyer'] is Map<String, dynamic>
          ? OrderParty.fromJson(json['buyer'] as Map<String, dynamic>)
          : null,
      seller: json['seller'] is Map<String, dynamic>
          ? OrderParty.fromJson(json['seller'] as Map<String, dynamic>)
          : null,
    );
  }
}