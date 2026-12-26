import 'package:flutter/material.dart';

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

        final berhasil = await AuthService.register(
            _nama.text,
            _email.text,
            _noWa.text.trim().replaceFirst(RegExp(r'^0'), '62'),
            _password.text,
            _role,
        );
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(
                    berhasil ? 'Akun dibuat, silakan masuk' : 'Email sudah terdaftar',
                ),
            ),
        );
        if (berhasil) Navigator.pop(context);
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