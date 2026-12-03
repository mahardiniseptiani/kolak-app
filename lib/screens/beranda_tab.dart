import 'package:flutter/material.dart';

import '../models/item.dart';
import '../models/user.dart';
import '../services/item_service.dart';
import '../widgets/item_card.dart';
import 'detail_screen.dart';

/// Tab Beranda: katalog barang dalam grid dua kolom,
/// dengan pencarian, sortir (menu), dan filter kategori satu baris.
class BerandaTab extends StatefulWidget {
  final User user;

  const BerandaTab({super.key, required this.user});

  @override
  State<BerandaTab> createState() => _BerandaTabState();
}

class _BerandaTabState extends State<BerandaTab> {
  final _service = ItemService();
  final _searchController = TextEditingController();

  List<Item> _items = [];
  List<ItemCategory> _categories = [];
  bool _loading = true;
  String? _error;

  String _query = '';
  String _sort = 'terbaru'; // 'terbaru' atau 'termurah'
  int? _categoryId; // null = semua kategori

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final cats = await _service.fetchCategories();
      if (!mounted) return;
      setState(() => _categories = cats);
    } catch (_) {
      // Kalau kategori gagal dimuat, chip kategori saja yang tidak tampil.
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final page = await _service.fetchItems(
        query: _query,
        sort: _sort,
        categoryId: _categoryId,
      );
      if (!mounted) return;
      setState(() {
        _items = page.items;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Barang gagal dimuat. Periksa koneksi lalu coba lagi.';
        _loading = false;
      });
    }
  }

  void _submitSearch(String value) {
    _query = value.trim();
    _load();
  }

  void _clearSearch() {
    _searchController.clear();
    _query = '';
    _load();
  }

  void _setSort(String sort) {
    if (_sort == sort) return;
    _sort = sort;
    _load();
  }

  void _setCategory(int? id) {
    if (_categoryId == id) return;
    _categoryId = id;
    _load();
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
      child: TextField(
        controller: _searchController,
        textInputAction: TextInputAction.search,
        onSubmitted: _submitSearch,
        decoration: InputDecoration(
          hintText: 'Cari barang...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: _clearSearch,
                ),
        ),
      ),
    );
  }

  Widget _buildSortMenu() {
    final label = _sort == 'termurah' ? 'Termurah' : 'Terbaru';

    return PopupMenuButton<String>(
      tooltip: 'Urutkan',
      onSelected: _setSort,
      itemBuilder: (_) => const [
        PopupMenuItem(value: 'terbaru', child: Text('Terbaru')),
        PopupMenuItem(value: 'termurah', child: Text('Termurah')),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE3E6EF)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.swap_vert, size: 18),
            const SizedBox(width: 4),
            Text(label),
            const Icon(Icons.arrow_drop_down, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterRow() {
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        children: [
          Center(child: _buildSortMenu()),
          const SizedBox(width: 12),
          ChoiceChip(
            label: const Text('Semua'),
            selected: _categoryId == null,
            onSelected: (_) => _setCategory(null),
          ),
          for (final c in _categories) ...[
            const SizedBox(width: 8),
            ChoiceChip(
              label: Text(c.name),
              selected: _categoryId == c.id,
              onSelected: (_) => _setCategory(c.id),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _load,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }

    if (_items.isEmpty) {
      return Center(
        child: Text(
          (_query.isEmpty && _categoryId == null)
              ? 'Belum ada barang'
              : 'Tidak ada barang yang cocok',
          textAlign: TextAlign.center,
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: GridView.builder(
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
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DetailScreen(itemId: _items[i].id),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildSearchBar(),
        _buildFilterRow(),
        Expanded(child: _buildBody()),
      ],
    );
  }
}