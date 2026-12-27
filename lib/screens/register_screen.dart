import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../services/auth_service.dart';
import '../theme.dart';
import '../widgets/field_berlabel.dart';
import '../widgets/logo_lagora.dart';
import '../widgets/pilih_peran.dart';

class RegisterScreen extends StatefulWidget {
    const RegisterScreen({super.key, required this.role});

    final String role;

    @override
    State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
    final _form = GlobalKey<FormState>();
    final _nama = TextEditingController();
    final _email = TextEditingController();
    final _noWa = TextEditingController();
    final _password = TextEditingController();
    late String _role = widget.role;
    String? _idCardPath;

    @override
    void dispose() {
        _nama.dispose();
        _email.dispose();
        _noWa.dispose();
        _password.dispose();
        super.dispose();
    }

    Future<void> _daftar() async {
        if (!_form.currentState!.validate()) return;
        if (_role == 'penjual' && _idCardPath == null) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Foto kartu identitas wajib ditambahkan untuk akun penjual')),
            );
            return;
        }

        final berhasil = await AuthService.register(
            _nama.text,
            _email.text,
            _noWa.text.trim().replaceFirst(RegExp(r'^0'), '62'),
            _password.text,
            _role,
            idCardPath: _role == 'penjual' ? _idCardPath : null,
        );
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(
                    berhasil
                        ? _role == 'penjual'
                            ? 'Pendaftaran penjual dikirim. Tunggu persetujuan admin sebelum masuk.'
                            : 'Akun dibuat, silakan masuk'
                        : 'Email sudah terdaftar',
                ),
            ),
        );
        if (berhasil) Navigator.pop(context);
    }

    Future<void> _pilihIdCard(ImageSource source) async {
        final image = await ImagePicker().pickImage(
            source: source,
            maxWidth: 1600,
            imageQuality: 85,
        );
        if (image == null) return;
        final folder = await getApplicationDocumentsDirectory();
        final ekstensi = p.extension(image.path).isEmpty ? '.jpg' : p.extension(image.path);
        final tujuan = p.join(
            folder.path,
            'id_card_${DateTime.now().millisecondsSinceEpoch}$ekstensi',
        );
        await File(image.path).copy(tujuan);
        if (mounted) setState(() => _idCardPath = tujuan);
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            body: SafeArea(
                child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                        key: _form,
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                                const SizedBox(height: 8),
                                const LogoLagora(),
                                const SizedBox(height: 24),
                                const Text(
                                    'Daftar',
                                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                    'Buat akun untuk jual beli barang bekas di Solo Raya.',
                                    style: TextStyle(fontSize: 15, color: teksRedup),
                                ),
                                const SizedBox(height: 24),
                                PilihPeran(
                                    role: _role,
                                    onChanged: (v) => setState(() => _role = v),
                                ),
                                const SizedBox(height: 20),
                                FieldBerlabel(
                                    label: 'Nama lengkap',
                                    controller: _nama,
                                    hint: 'Nama kamu',
                                    validator: (v) => v.isEmpty ? 'Nama wajib diisi' : null,
                                ),
                                const SizedBox(height: 20),
                                FieldBerlabel(
                                    label: 'Email',
                                    controller: _email,
                                    hint: 'contoh@email.com',
                                    keyboard: TextInputType.emailAddress,
                                    validator: (v) => RegExp(r'^\S+@\S+\.\S+$').hasMatch(v)
                                        ? null
                                        : 'Email tidak valid',
                                ),
                                const SizedBox(height: 20),
                                FieldBerlabel(
                                    label: 'Nomor WhatsApp',
                                    controller: _noWa,
                                    hint: '08xxxxxxxxxx',
                                    keyboard: TextInputType.phone,
                                    validator: (v) => RegExp(r'^(62|0)\d{8,13}$').hasMatch(v)
                                        ? null
                                        : 'Awali dengan 08 atau 62, hanya angka',
                                ),
                                const SizedBox(height: 20),
                                FieldBerlabel(
                                    label: 'Kata sandi',
                                    controller: _password,
                                    hint: 'Minimal 6 karakter',
                                    rahasia: true,
                                    validator: (v) => v.length < 6 ? 'Minimal 6 karakter' : null,
                                ),
                                if (_role == 'penjual') ...[
                                    const SizedBox(height: 20),
                                    const Text(
                                        'Foto kartu identitas',
                                        style: TextStyle(fontWeight: FontWeight.w600),
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                        'Unggah gambar KTP atau kartu identitas yang jelas.',
                                        style: TextStyle(fontSize: 13, color: teksRedup),
                                    ),
                                    const SizedBox(height: 10),
                                    if (_idCardPath != null)
                                        ClipRRect(
                                            borderRadius: BorderRadius.circular(14),
                                            child: Image.file(
                                                File(_idCardPath!),
                                                height: 190,
                                                width: double.infinity,
                                                fit: BoxFit.cover,
                                            ),
                                        )
                                    else
                                        Container(
                                            height: 120,
                                            width: double.infinity,
                                            decoration: BoxDecoration(
                                                color: const Color(0xFFE5EFE8),
                                                borderRadius: BorderRadius.circular(14),
                                                border: Border.all(color: garis),
                                            ),
                                            child: const Column(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                    Icon(Icons.badge_outlined, size: 34, color: hijauTua),
                                                    SizedBox(height: 6),
                                                    Text('Belum ada gambar dipilih', style: TextStyle(color: teksRedup)),
                                                ],
                                            ),
                                        ),
                                    const SizedBox(height: 10),
                                    Row(children: [
                                        Expanded(
                                            child: FilledButton.tonalIcon(
                                                onPressed: () => _pilihIdCard(ImageSource.camera),
                                                icon: const Icon(Icons.photo_camera_outlined),
                                                label: const Text('Ambil foto'),
                                            ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                            child: OutlinedButton.icon(
                                                onPressed: () => _pilihIdCard(ImageSource.gallery),
                                                icon: const Icon(Icons.photo_library_outlined),
                                                label: const Text('Pilih gambar'),
                                            ),
                                        ),
                                    ]),
                                ],
                                const SizedBox(height: 28),
                                SizedBox(
                                    width: double.infinity,
                                    child: FilledButton(
                                        onPressed: _daftar,
                                        child: const Text('Daftar'),
                                    ),
                                ),
                                const SizedBox(height: 12),
                                Center(
                                    child: TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text.rich(
                                            TextSpan(
                                                text: 'Sudah punya akun? ',
                                                style: TextStyle(color: teksRedup),
                                                children: [
                                                    TextSpan(
                                                        text: 'Masuk',
                                                        style: TextStyle(
                                                            color: hijauTua,
                                                            fontWeight: FontWeight.w600,
                                                        ),
                                                    ),
                                                ],
                                            ),
                                        ),
                                    ),
                                ),
                            ],
                        ),
                    ),
                ),
            ),
        );
    }
}
