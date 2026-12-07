import 'package:flutter/material.dart';

import '../models/item.dart';
import '../services/favorite_service.dart';
import '../widgets/item_card.dart';
import 'detail_screen.dart';

/// Tab Favorit: daftar barang yang sudah difavoritkan.
/// Tarik ke bawah untuk memperbarui.
class FavoritTab extends StatefulWidget {
  const FavoritTab({super.key});

  @override
  State<FavoritTab> createState() => _FavoritTabState();
}

class _FavoritTabState extends State<FavoritTab> {
  final _service = FavoriteService();

  List<Item> _items = [];
  bool _loading = true;
  String? _error;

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
      final items = await _service.fetchFavorites();
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
      });
    } on FavoriteAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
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

  /// Buka detail; setelah kembali, muat ulang karena favorit
  /// mungkin diubah di halaman detail.
  Future<void> _openDetail(int itemId) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailScreen(itemId: itemId)),
    );
    if (!mounted) return;
    _load();
  }

  Widget _buildMessage(String text, {bool withRetry = false}) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.25),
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

    if (_items.isEmpty) {
      return _buildMessage(
        'Belum ada barang favorit.\nKetuk ikon hati di halaman detail barang.',
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 190,
          mainAxisExtent: 300,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        itemCount: _items.length,
        itemBuilder: (_, i) => ItemCard(
          item: _items[i],
          onTap: () => _openDetail(_items[i].id),
        ),
      ),
    );
  }
}