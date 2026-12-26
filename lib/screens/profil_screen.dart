import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/auth_service.dart';
import '../theme.dart';
import 'login_screen.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key, required this.user});

  final Map<String, Object?> user;

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  String? _foto;
  late Map<String, Object?> _user = widget.user;

  Future<void> _edit() async {
    final form = GlobalKey<FormState>();
    var nama = '${_user['nama']}';
    var email = '${_user['email']}';
    var noWa = '${_user['no_wa']}';
    final simpan = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      builder: (context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
        child: Form(
          key: form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Edit profil', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const Text('Perbarui informasi akunmu', style: TextStyle(color: teksRedup)),
              const SizedBox(height: 20),
              TextFormField(
                initialValue: nama,
                keyboardType: TextInputType.name,
                decoration: InputDecoration(labelText: 'Nama', prefixIcon: const Icon(Icons.person_outline)),
                onChanged: (v) => nama = v,
                validator: (v) => v!.trim().isEmpty ? 'Nama wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: email,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(labelText: 'Email', prefixIcon: const Icon(Icons.mail_outline)),
                onChanged: (v) => email = v,
                validator: (v) => RegExp(r'^\S+@\S+\.\S+$').hasMatch(v!.trim()) ? null : 'Email tidak valid',
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: noWa,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(labelText: 'Nomor WhatsApp', prefixIcon: const Icon(Icons.phone_outlined)),
                onChanged: (v) => noWa = v,
                validator: (v) => RegExp(r'^(62|0)\d{8,13}$').hasMatch(v!.trim()) ? null : 'Awali dengan 08 atau 62',
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                onPressed: () {
                  if (form.currentState!.validate()) Navigator.pop(context, true);
                },
                icon: const Icon(Icons.check),
                label: const Text('Simpan perubahan'),
              ),
              const SizedBox(height: 8),
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
            ],
          ),
        ),
      ),
    );
    if (simpan != true) return;

    final berhasil = await AuthService.ubahProfil(
      _user['id'] as int,
      nama,
      email,
      noWa.trim().replaceFirst(RegExp(r'^0'), '62'),
    );
    final baru = await AuthService.currentUser();
    if (!mounted) return;
    if (baru != null) setState(() => _user = baru);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(berhasil ? 'Profil diperbarui' : 'Email sudah dipakai akun lain')),
    );
  }
  String get _kunci => 'foto_profil_${widget.user['id']}';

  @override
  void initState() {
    super.initState();
    AuthService.currentUser().then((baru) {
      if (mounted && baru != null) setState(() => _user = baru);
    });
    SharedPreferences.getInstance().then((prefs) {
      if (mounted) setState(() => _foto = prefs.getString(_kunci));
    });
  }

  Future<void> _hapusFoto() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus foto profil?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (yakin != true) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kunci);
    if (mounted) setState(() => _foto = null);
  }

  Future<void> _pilihFoto() async {
    final file = await ImagePicker()
        .pickImage(source: ImageSource.gallery, maxWidth: 512, imageQuality: 80);
    if (file == null) return;
    final folder = await getApplicationDocumentsDirectory();
    final tujuan = p.join(folder.path, p.basename(file.path));
    await File(file.path).copy(tujuan);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kunci, tujuan);
    if (mounted) setState(() => _foto = tujuan);
  }

  Future<void> _keluar(BuildContext context) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Keluar')),
        ],
      ),
    );
    if (yakin != true) return;

    await AuthService.logout();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (_) => false,
    );
  }

  Widget _baris(IconData ikon, String label, String nilai) {
    return ListTile(
      leading: Icon(ikon, color: hijauTua),
      title: Text(label, style: const TextStyle(fontSize: 12, color: teksRedup)),
      subtitle: Text(nilai, style: const TextStyle(fontSize: 15, color: teksUtama)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    final nama = '${user['nama']}';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        actions: [
          TextButton.icon(
            onPressed: _edit,
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: const Text('Edit'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16) +
            EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [hijauTua, Color(0xFF2F6B45)],
              ),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              children: [
                GestureDetector(
                  onTap: _pilihFoto,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 56,
                        backgroundColor: Colors.white,
                        child: CircleAvatar(
                          radius: 52,
                          backgroundColor: hijauMuda,
                          backgroundImage: _foto == null ? null : FileImage(File(_foto!)),
                          child: _foto != null
                              ? null
                              : Text(
                            nama.isEmpty ? '?' : nama[0].toUpperCase(),
                            style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: hijauTua),
                          ),
                        ),
                      ),
                      const Positioned(
                        right: 0,
                        bottom: 0,
                        child: CircleAvatar(
                          radius: 18,
                          backgroundColor: hijauMuda,
                          child: Icon(Icons.photo_camera, size: 18, color: hijauTua),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_foto != null)
                  TextButton.icon(
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    onPressed: _hapusFoto,
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Hapus foto'),
                  ),
                const SizedBox(height: 16),
                Text(
                  nama,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(color: hijauMuda, borderRadius: BorderRadius.circular(999)),
                  child: Text(
                    user['role'] == 'penjual' ? 'Penjual' : 'Pembeli',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: hijauTua),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: 8),
            child: Text('Informasi akun', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          Card(
            child: Column(
              children: [
                _baris(Icons.mail_outline, 'Email', '${user['email']}'),
                const Divider(height: 1, indent: 56),
                _baris(Icons.phone_outlined, 'Nomor WhatsApp', '${user['no_wa']}'),
              ],
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF9B2C1F),
              backgroundColor: const Color(0xFFF8E9E4),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: () => _keluar(context),
            icon: const Icon(Icons.logout),
            label: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}