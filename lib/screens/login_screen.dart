import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme.dart';
import '../widgets/field_berlabel.dart';
import '../widgets/logo_lagora.dart';
import '../widgets/pilih_peran.dart';
import 'home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
    const LoginScreen({super.key});

    @override
    State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
    final _form = GlobalKey<FormState>();
    final _email = TextEditingController();
    final _password = TextEditingController();
    String _role = 'pembeli';

    @override
    void dispose() {
        _email.dispose();
        _password.dispose();
        super.dispose();
    }

    Future<void> _login() async {
        if (!_form.currentState!.validate()) return;

        final user = await AuthService.login(_email.text, _password.text, _role);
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
                                    'Masuk',
                                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                    'Lanjutkan transaksi barang bekas di sekitar Solo Raya.',
                                    style: TextStyle(fontSize: 15, color: teksRedup),
                                ),
                                const SizedBox(height: 24),
                                PilihPeran(
                                    role: _role,
                                    onChanged: (v) => setState(() => _role = v),
                                ),
                                const SizedBox(height: 20),
                                FieldBerlabel(
                                    label: 'Email',
                                    controller: _email,
                                    hint: 'contoh@email.com',
                                    keyboard: TextInputType.emailAddress,
                                    validator: (v) => v.isEmpty ? 'Email wajib diisi' : null,
                                ),
                                const SizedBox(height: 20),
                                FieldBerlabel(
                                    label: 'Kata sandi',
                                    controller: _password,
                                    hint: 'Masukkan kata sandi',
                                    rahasia: true,
                                    validator: (v) => v.isEmpty ? 'Kata sandi wajib diisi' : null,
                                ),
                                const SizedBox(height: 28),
                                SizedBox(
                                    width: double.infinity,
                                    child: FilledButton(
                                        onPressed: _login,
                                        child: const Text('Masuk'),
                                    ),
                                ),
                                const SizedBox(height: 12),
                                Center(
                                    child: TextButton(
                                        onPressed: () => Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                                builder: (_) => RegisterScreen(role: _role),
                                            ),
                                        ),
                                        child: const Text.rich(
                                            TextSpan(
                                                text: 'Belum punya akun? ',
                                                style: TextStyle(color: teksRedup),
                                                children: [
                                                    TextSpan(
                                                        text: 'Daftar',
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
