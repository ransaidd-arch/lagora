import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
    const LoginScreen({super.key, required this.role});

    final String role;

    @override
    State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
    final _form = GlobalKey<FormState>();
    final _email = TextEditingController();
    final _password = TextEditingController();

    @override
    void dispose() {
        _email.dispose();
        _password.dispose();
        super.dispose();
    }

    Future<void> _login() async {
        if (!_form.currentState!.validate()) return;

        final user = await AuthService.login(
            _email.text,
            _password.text,
            widget.role,
        );
        if (!mounted) return;

        if (user == null) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Email atau password salah')),
            );
            return;
        }
        Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => HomeScreen(user: user)),
            (_) => false,
        );
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(title: Text('Masuk sebagai ${widget.role}')),
            body: Center(
                child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                        key: _form,
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                                const Text(
                                    'Lagora',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
                                ),
                                const Text(
                                    'Barang lama bertemu pemilik baru',
                                    textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 32),
                                TextFormField(
                                    controller: _email,
                                    keyboardType: TextInputType.emailAddress,
                                    decoration: const InputDecoration(labelText: 'Email'),
                                    validator: (v) =>
                                        v!.trim().isEmpty ? 'Email wajib diisi' : null,
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                    controller: _password,
                                    obscureText: true,
                                    decoration: const InputDecoration(labelText: 'Password'),
                                    validator: (v) =>
                                        v!.isEmpty ? 'Password wajib diisi' : null,
                                ),
                                const SizedBox(height: 24),
                                FilledButton(onPressed: _login, child: const Text('Masuk')),
                                TextButton(
                                    onPressed: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) => RegisterScreen(role: widget.role),
                                        ),
                                    ),
                                    child: const Text('Belum punya akun? Daftar'),
                                ),
                            ],
                        ),
                    ),
                ),
            ),
        );
    }
}
