import 'package:flutter/material.dart';

import '../services/auth_service.dart';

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
            _noWa.text,
            _password.text,
            widget.role,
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

    Widget _input(
        TextEditingController controller,
        String label,
        String? Function(String) cek, {
        TextInputType? keyboard,
        bool rahasia = false,
    }) {
        return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: TextFormField(
                controller: controller,
                keyboardType: keyboard,
                obscureText: rahasia,
                decoration: InputDecoration(labelText: label),
                validator: (v) => cek(v!.trim()),
            ),
        );
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(title: Text('Daftar sebagai ${widget.role}')),
            body: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                    key: _form,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                            _input(
                                _nama,
                                'Nama',
                                (v) => v.isEmpty ? 'Nama wajib diisi' : null,
                            ),
                            _input(
                                _email,
                                'Email',
                                (v) => RegExp(r'^\S+@\S+\.\S+$').hasMatch(v)
                                    ? null
                                    : 'Email tidak valid',
                                keyboard: TextInputType.emailAddress,
                            ),
                            _input(
                                _noWa,
                                'Nomor WhatsApp (628...)',
                                (v) => RegExp(r'^62\d{8,13}$').hasMatch(v)
                                    ? null
                                    : 'Awali dengan 62, hanya angka',
                                keyboard: TextInputType.phone,
                            ),
                            _input(
                                _password,
                                'Password',
                                (v) => v.length < 6 ? 'Minimal 6 karakter' : null,
                                rahasia: true,
                            ),
                            FilledButton(onPressed: _daftar, child: const Text('Daftar')),
                        ],
                    ),
                ),
            ),
        );
    }
}
