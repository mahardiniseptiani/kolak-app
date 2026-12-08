import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/item.dart';
import '../services/item_create_service.dart';
import '../services/item_service.dart';

/// Tab Jual: form menambah barang (maksimal 5 foto).
class JualTab extends StatefulWidget {
  const JualTab({super.key});

  @override
  State<JualTab> createState() => _JualTabState();
}

class _JualTabState extends State<JualTab> {
  static const _maxPhotos = 5;

  final _itemService = ItemService();
  final _createService = ItemCreateService();
  final _picker = ImagePicker();

  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _areaController = TextEditingController();

  List<ItemCategory> _categories = [];
  int? _categoryId;
  String _condition = 'baik';
  final List<XFile> _photos = [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final cats = await _itemService.fetchCategories();
      if (!mounted) return;
      setState(() => _categories = cats);
    } catch (_) {
      if (!mounted) return;
      _showMessage('Kategori gagal dimuat. Periksa koneksi.');
    }
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickPhotos() async {
    final sisa = _maxPhotos - _photos.length;
    if (sisa <= 0) {
      _showMessage('Maksimal $_maxPhotos foto.');
      return;
    }
    try {
      final picked = await _picker.pickMultiImage(limit: sisa > 1 ? sisa : null);
      if (picked.isEmpty) return;
      if (!mounted) return;
      setState(() {
        _photos.addAll(picked.take(sisa));
      });
      if (picked.length > sisa) {
        _showMessage('Hanya $_maxPhotos foto yang dipakai.');
      }
    } catch (_) {
      if (!mounted) return;
      _showMessage('Foto gagal dipilih.');
    }
  }

  void _resetForm() {
    _titleController.clear();
    _descController.clear();
    _priceController.clear();
    _areaController.clear();
    setState(() {
      _categoryId = null;
      _condition = 'baik';
      _photos.clear();
    });
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    final desc = _descController.text.trim();
    final price = int.tryParse(_priceController.text.trim());

    if (_photos.isEmpty) {
      _showMessage('Tambahkan minimal 1 foto.');
      return;
    }
    if (title.isEmpty) {
      _showMessage('Judul wajib diisi.');
      return;
    }
    if (_categoryId == null) {
      _showMessage('Pilih kategori dulu.');
      return;
    }
    if (price == null || price < 0) {
      _showMessage('Harga harus berupa angka (tanpa titik).');
      return;
    }
    if (desc.isEmpty) {
      _showMessage('Deskripsi wajib diisi.');
      return;
    }

    setState(() => _saving = true);
    final result = await _createService.createItem(
      categoryId: _categoryId!,
      title: title,
      description: desc,
      price: price,
      condition: _condition,
      area: _areaController.text,
      images: _photos,
    );
    if (!mounted) return;
    setState(() => _saving = false);

    _showMessage(result.message);
    if (result.success) _resetForm();
  }

  Widget _buildPhotoRow() {
    return SizedBox(
      height: 92,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (var i = 0; i < _photos.length; i++)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: FutureBuilder<List<int>>(
                      future: _photos[i].readAsBytes(),
                      builder: (_, snap) {
                        if (!snap.hasData) {
                          return Container(
                            width: 92,
                            height: 92,
                            color: const Color(0xFFE6E8EF),
                          );
                        }
                        return Image.memory(
                          snap.data! as dynamic,
                          width: 92,
                          height: 92,
                          fit: BoxFit.cover,
                        );
                      },
                    ),
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: InkWell(
                      onTap: () => setState(() => _photos.removeAt(i)),
                      child: const CircleAvatar(
                        radius: 11,
                        backgroundColor: Colors.black54,
                        child: Icon(Icons.close, size: 14, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (_photos.length < _maxPhotos)
            InkWell(
              onTap: _pickPhotos,
              child: Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE3E6EF)),
                ),
                child: const Icon(Icons.add_a_photo_outlined),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Jual barang',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Text('Foto (${_photos.length}/$_maxPhotos)'),
        const SizedBox(height: 8),
        _buildPhotoRow(),
        const SizedBox(height: 16),
        TextField(
          controller: _titleController,
          decoration: const InputDecoration(labelText: 'Judul barang'),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          initialValue: _categoryId,
          decoration: const InputDecoration(labelText: 'Kategori'),
          items: [
            for (final c in _categories)
              DropdownMenuItem(value: c.id, child: Text(c.name)),
          ],
          onChanged: (v) => setState(() => _categoryId = v),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _priceController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Harga (Rp)',
            helperText: 'Angka saja, contoh: 45000',
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _condition,
          decoration: const InputDecoration(labelText: 'Kondisi'),
          items: const [
            DropdownMenuItem(value: 'seperti_baru', child: Text('Seperti baru')),
            DropdownMenuItem(value: 'baik', child: Text('Baik')),
            DropdownMenuItem(value: 'layak_pakai', child: Text('Layak pakai')),
          ],
          onChanged: (v) => setState(() => _condition = v ?? 'baik'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _areaController,
          decoration: const InputDecoration(
            labelText: 'Area kos (opsional)',
            prefixIcon: Icon(Icons.place_outlined),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _descController,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Deskripsi',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: _saving ? null : _submit,
          child: _saving
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Pasang barang'),
        ),
      ],
    );
  }
}