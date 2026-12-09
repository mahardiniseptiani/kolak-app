import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/item.dart';
import '../services/favorite_service.dart';
import '../services/item_service.dart';
import '../services/order_service.dart';
import '../widgets/item_card.dart';

/// Halaman detail satu barang.
class DetailScreen extends StatefulWidget {
  final int itemId;

  const DetailScreen({super.key, required this.itemId});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
    final _service = ItemService();
    final _favoriteService = FavoriteService();
  final _orderService = OrderService();
  bool _orderBusy = false;
  final _pageController = PageController();

  Item? _item;
  bool _loading = true;
  String? _error;
    int _photoIndex = 0;
  bool _isFavorite = false;
  bool _favoriteBusy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

        try {
      final item = await _service.fetchItem(widget.itemId);
      if (!mounted) return;
      setState(() {
        _item = item;
        _loading = false;
      });
      _loadFavoriteStatus();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Detail barang gagal dimuat. Periksa koneksi lalu coba lagi.';
        _loading = false;
      });
    }
  }
    void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  /// Cek apakah barang ini sudah ada di daftar favorit.
  /// Kalau belum login atau gagal, hati tetap kosong (tanpa pesan).
  Future<void> _loadFavoriteStatus() async {
    try {
      final ids = await _favoriteService.fetchFavoriteIds();
      if (!mounted) return;
      setState(() => _isFavorite = ids.contains(widget.itemId));
    } catch (_) {
      // Dibiarkan diam; pesan jelas muncul saat hati diketuk.
    }
  }

  /// Ketuk hati: tambah atau hapus favorit.
  Future<void> _toggleFavorite() async {
    if (_favoriteBusy) return;
    setState(() => _favoriteBusy = true);

    try {
      if (_isFavorite) {
        await _favoriteService.remove(widget.itemId);
        if (!mounted) return;
        setState(() => _isFavorite = false);
        _showMessage('Dihapus dari favorit');
      } else {
        await _favoriteService.add(widget.itemId);
        if (!mounted) return;
        setState(() => _isFavorite = true);
        _showMessage('Ditambahkan ke favorit');
      }
    } on FavoriteAuthException catch (e) {
      if (!mounted) return;
      _showMessage(e.message);
    } catch (e) {
      if (!mounted) return;
      _showMessage(
          e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _favoriteBusy = false);
    }
  }
    /// Ubah nomor lokal (08xxx) menjadi format internasional (628xxx).
  String _waNumber(String raw) {
    var digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('0')) {
      digits = '62${digits.substring(1)}';
    }
    return digits;
  }

  /// Buka WhatsApp penjual dengan pesan otomatis.
  Future<void> _contactSeller(Item item) async {
    final phone = item.seller?.phone;
    if (phone == null || phone.trim().isEmpty) {
      _showMessage('Penjual belum mengisi nomor HP.');
      return;
    }

    final text = 'Halo, saya tertarik dengan "${item.title}" '
        '(${formatRupiah(item.price)}) di KOLAK. Apakah masih tersedia?';
    final uri = Uri.https('wa.me', '/${_waNumber(phone)}', {'text': text});

    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && mounted) _showMessage('WhatsApp tidak bisa dibuka.');
    } catch (_) {
      if (!mounted) return;
      _showMessage('WhatsApp tidak bisa dibuka.');
    }
  }
    /// Pembeli mengajukan pesanan (COD, bayar saat bertemu).
  Future<void> _requestOrder(Item item) async {
    if (_orderBusy) return;

    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ajukan beli?'),
        content: Text(
          'Ajukan pembelian "${item.title}" seharga '
          '${formatRupiah(item.price)}? Pembayaran dilakukan langsung '
          '(COD) saat bertemu penjual.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ajukan'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;

    setState(() => _orderBusy = true);
    final result = await _orderService.createOrder(item.id);
    if (!mounted) return;
    setState(() => _orderBusy = false);

    _showMessage(result.message);
    if (result.success) _load();
  }
  Widget _buildGallery(Item item) {
    final images = item.images;

    if (images.isEmpty) {
      return AspectRatio(
        aspectRatio: 1,
        child: Container(
          color: const Color(0xFFE6E8EF),
          child: const Icon(Icons.image_not_supported_outlined, size: 48),
        ),
      );
    }

    return AspectRatio(
      aspectRatio: 1,
      child: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: images.length,
            onPageChanged: (i) => setState(() => _photoIndex = i),
            itemBuilder: (_, i) => Image.network(
              images[i].url,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: const Color(0xFFE6E8EF),
                child: const Icon(Icons.broken_image_outlined, size: 48),
              ),
            ),
          ),
          if (images.length > 1)
            Positioned(
              bottom: 12,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < images.length; i++)
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == _photoIndex
                            ? const Color(0xFF0B2A5B)
                            : Colors.white,
                        border: Border.all(color: const Color(0xFF0B2A5B)),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.black54),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  Widget _buildContent(Item item) {
    final seller = item.seller;

    return ListView(
      children: [
        _buildGallery(item),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                formatRupiah(item.price),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0B2A5B),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                item.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  Chip(label: Text(item.conditionLabel)),
                  if (item.category != null)
                    Chip(label: Text(item.category!.name)),
                ],
              ),
              if (item.area != null && item.area!.isNotEmpty)
                _infoRow(Icons.place_outlined, item.area!),
              const SizedBox(height: 16),
              const Text(
                'Deskripsi',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Text(item.description),
              if (seller != null) ...[
                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 8),
                const Text(
                  'Penjual',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                _infoRow(Icons.person_outline, seller.name),
                if (seller.campus != null && seller.campus!.isNotEmpty)
                  _infoRow(Icons.school_outlined, seller.campus!),
                if (seller.boardingArea != null &&
                    seller.boardingArea!.isNotEmpty)
                  _infoRow(Icons.home_outlined, 'Kos area ${seller.boardingArea}'),
                if (seller.phone != null && seller.phone!.isNotEmpty)
                  _infoRow(Icons.phone_outlined, seller.phone!),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _contactSeller(item),
                    icon: const Icon(Icons.chat_outlined),
                                        label: const Text('Hubungi penjual'),
                  ),
                ),
                const SizedBox(height: 8),
                if (item.status == 'tersedia')
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _orderBusy ? null : () => _requestOrder(item),
                      icon: const Icon(Icons.shopping_bag_outlined),
                      label: const Text('Ajukan beli'),
                    ),
                  )
                else
                  const Center(
                    child: Text(
                      'Barang ini sedang dipesan atau sudah terjual',
                      style: TextStyle(color: Colors.black54),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null || _item == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error ?? 'Barang tidak ditemukan',
                textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _load,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }

    return _buildContent(_item!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Barang'),
        actions: [
          IconButton(
            tooltip: _isFavorite ? 'Hapus dari favorit' : 'Tambah ke favorit',
            onPressed: _favoriteBusy ? null : _toggleFavorite,
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? Colors.red : null,
            ),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }
}