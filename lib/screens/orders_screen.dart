import 'package:flutter/material.dart';

import '../models/order.dart';
import '../services/order_service.dart';
import '../widgets/item_card.dart';

/// Layar Pesanan saya: tab Pembelian dan tab Penjualan.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Transaksi saya'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Pembelian'),
              Tab(text: 'Penjualan'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _OrderList(role: 'buyer'),
            _OrderList(role: 'seller'),
          ],
        ),
      ),
    );
  }
}

class _OrderList extends StatefulWidget {
  final String role; // 'buyer' atau 'seller'

  const _OrderList({required this.role});

  @override
  State<_OrderList> createState() => _OrderListState();
}

class _OrderListState extends State<_OrderList> {
  final _service = OrderService();

  List<Order> _orders = [];
  bool _loading = true;
  String? _error;
  bool _busy = false;

  bool get _isSeller => widget.role == 'seller';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final orders = await _service.fetchOrders(widget.role);
      if (!mounted) return;
      setState(() {
        _orders = orders;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  /// Jalankan satu aksi (terima, tolak, batalkan, selesai), lalu muat ulang.
  Future<void> _act(Future<OrderResult> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    final result = await action();
    if (!mounted) return;
    setState(() => _busy = false);
    _showMessage(result.message);
    _load();
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'diajukan':
        return const Color(0xFFF5A623);
      case 'diproses':
        return const Color(0xFF0B2A5B);
      case 'selesai':
        return Colors.green;
      default:
        return Colors.black54;
    }
  }

    Widget _buildActions(Order order) {
    Widget? child;

    if (_isSeller && order.status == 'diajukan') {
      child = Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed:
                  _busy ? null : () => _act(() => _service.accept(order.id)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 44),
              ),
              child: const Text('Terima'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed:
                  _busy ? null : () => _act(() => _service.reject(order.id)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 44),
              ),
              child: const Text('Tolak'),
            ),
          ),
        ],
      );
        } else if (_isSeller && order.status == 'diproses') {
      child = Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed:
                  _busy ? null : () => _act(() => _service.complete(order.id)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 44),
              ),
              child: const Text('Selesai'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed:
                  _busy ? null : () => _act(() => _service.cancel(order.id)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 44),
              ),
              child: const Text('Batalkan'),
            ),
          ),
        ],
      );
    } else if (!_isSeller && order.status == 'diproses') {
      child = Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton(
          onPressed:
              _busy ? null : () => _act(() => _service.cancel(order.id)),
          child: const Text('Batalkan'),
        ),
      );
    } else if (!_isSeller && order.status == 'diajukan') {
      child = Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton(
          onPressed:
              _busy ? null : () => _act(() => _service.cancel(order.id)),
          child: const Text('Batalkan'),
        ),
      );
    }

    if (child == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: child,
    );
  }

  Widget _buildCard(Order order) {
    final item = order.item;
    final imageUrl = item?.firstImageUrl;
    final other = _isSeller ? order.buyer : order.seller;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: imageUrl == null
                      ? Container(
                          width: 64,
                          height: 64,
                          color: const Color(0xFFE6E8EF),
                          child: const Icon(Icons.image_not_supported_outlined),
                        )
                      : Image.network(
                          imageUrl,
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 64,
                            height: 64,
                            color: const Color(0xFFE6E8EF),
                            child: const Icon(Icons.broken_image_outlined),
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item?.title ?? 'Barang',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        formatRupiah(order.price),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0B2A5B),
                        ),
                      ),
                      if (other != null)
                        Text(
                          _isSeller
                              ? 'Pembeli: ${other.name}'
                              : 'Penjual: ${other.name}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  order.statusLabel,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: _statusColor(order.status),
                  ),
                ),
              ],
            ),
            _buildActions(order),
          ],
        ),
      ),
    );
  }

  Widget _buildMessage(String text, {bool withRetry = false}) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.2),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(text, textAlign: TextAlign.center),
          ),
          if (withRetry) ...[
            const SizedBox(height: 12),
            Center(
              child: OutlinedButton(
                onPressed: _load,
                child: const Text('Coba lagi'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return _buildMessage(_error!, withRetry: true);
    }
    if (_orders.isEmpty) {
      return _buildMessage(
        _isSeller ? 'Belum ada pesanan masuk.' : 'Belum ada pembelian.',
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        itemCount: _orders.length,
        itemBuilder: (_, i) => _buildCard(_orders[i]),
      ),
    );
  }
}