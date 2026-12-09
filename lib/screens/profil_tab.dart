import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../config/api_config.dart';
import '../models/user.dart';
import '../services/profile_service.dart';
import 'orders_screen.dart';

/// Tab Profil: foto, data diri yang bisa diedit, dan tombol Keluar.
class ProfilTab extends StatefulWidget {
  final User user;
  final ValueChanged<User> onUserChanged;
  final VoidCallback onLogout;

  const ProfilTab({
    super.key,
    required this.user,
    required this.onUserChanged,
    required this.onLogout,
  });

  @override
  State<ProfilTab> createState() => _ProfilTabState();
}

class _ProfilTabState extends State<ProfilTab> {
  final _service = ProfileService();
  final _picker = ImagePicker();

  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _campusController;
  late final TextEditingController _areaController;

  late User _user;
  bool _saving = false;
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    _user = widget.user;
    _nameController = TextEditingController(text: _user.name);
    _phoneController = TextEditingController(text: _user.phone ?? '');
    _campusController = TextEditingController(text: _user.campus ?? '');
    _areaController = TextEditingController(text: _user.boardingArea ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _campusController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void _applyUser(User user) {
    setState(() => _user = user);
    widget.onUserChanged(user);
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showMessage('Nama wajib diisi.');
      return;
    }

    setState(() => _saving = true);
    final result = await _service.updateProfile(
      name: name,
      phone: _phoneController.text.trim(),
      campus: _campusController.text.trim(),
      boardingArea: _areaController.text.trim(),
    );
    if (!mounted) return;
    setState(() => _saving = false);

    _showMessage(result.message);
    if (result.success && result.user != null) _applyUser(result.user!);
  }

  Future<void> _changePhoto() async {
    if (_uploading) return;
    try {
      final picked = await _picker.pickImage(source: ImageSource.gallery);
      if (picked == null) return;

      setState(() => _uploading = true);
      final result = await _service.uploadPhoto(picked);
      if (!mounted) return;
      setState(() => _uploading = false);

      _showMessage(result.message);
      if (result.success && result.user != null) _applyUser(result.user!);
    } catch (_) {
      if (!mounted) return;
      setState(() => _uploading = false);
      _showMessage('Foto gagal dipilih.');
    }
  }

  Widget _buildAvatar() {
    final photo = _user.photo;
    final hasPhoto = photo != null && photo.isNotEmpty;

    return Center(
      child: GestureDetector(
        onTap: _changePhoto,
        child: Stack(
          children: [
            CircleAvatar(
              radius: 48,
              backgroundColor: const Color(0xFFE6E8EF),
              backgroundImage: hasPhoto
                  ? NetworkImage('${ApiConfig.baseUrl}/media/$photo')
                  : null,
              child: hasPhoto
                  ? null
                  : const Icon(Icons.person, size: 48, color: Colors.black45),
            ),
            if (_uploading)
              const Positioned.fill(
                child: Center(child: CircularProgressIndicator()),
              ),
            Positioned(
              right: 0,
              bottom: 0,
              child: CircleAvatar(
                radius: 15,
                backgroundColor: const Color(0xFF0B2A5B),
                child: const Icon(Icons.camera_alt,
                    size: 15, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildAvatar(),
        const SizedBox(height: 8),
        Center(child: Text(_user.email)),
        const SizedBox(height: 20),
        TextField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'Nama',
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Nomor HP',
            helperText: 'Contoh: 628123456789 (dipakai pembeli menghubungi)',
            prefixIcon: Icon(Icons.phone_outlined),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _campusController,
          decoration: const InputDecoration(
            labelText: 'Kampus',
            prefixIcon: Icon(Icons.school_outlined),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _areaController,
          decoration: const InputDecoration(
            labelText: 'Area kos',
            prefixIcon: Icon(Icons.home_outlined),
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Simpan profil'),
        ),
        const SizedBox(height: 12),
                OutlinedButton.icon(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const OrdersScreen()),
          ),
          icon: const Icon(Icons.receipt_long_outlined),
          label: const Text('Transaksi saya'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: widget.onLogout,
          icon: const Icon(Icons.logout),
          label: const Text('Keluar'),
        ),
      ],
    );
  }
}