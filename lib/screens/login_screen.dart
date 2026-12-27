import 'dart:async';

import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme.dart';
import '../widgets/field_berlabel.dart';
import '../widgets/logo_lagora.dart';
import '../widgets/pilih_peran.dart';
import 'admin_login_screen.dart';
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
    int _ketukanLogo = 0;
    Timer? _timerLogo;

    void _ketukLogo() {
        _timerLogo?.cancel();
        _ketukanLogo++;

        if (_ketukanLogo >= 5) {
            _ketukanLogo = 0;
            Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
            );
            return;
        }

        _timerLogo = Timer(const Duration(seconds: 2), () {
            _ketukanLogo = 0;
        });
    }

    @override
    void dispose() {
        _timerLogo?.cancel();
        _email.dispose();
        _password.dispose();
        super.dispose();
    }

    Future<void> _login() async {
        if (!_form.currentState!.validate()) return;

        final user = await AuthService.login(_email.text, _password.text, _role);
        if (!mounted) return;

        if (user?['_login_error'] == 'menunggu') {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Pendaftaran penjual sedang menunggu persetujuan admin')),
            );
            return;
        }
        if (user?['_login_error'] == 'ditolak') {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Pendaftaran penjual ditolak. Hubungi admin untuk informasi.')),
            );
            return;
        }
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
            backgroundColor: hijauTua,
            body: SafeArea(
                child: Column(
                    children: [
                        Padding(
                            padding: const EdgeInsets.fromLTRB(24, 20, 24, 26),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                    GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTap: _ketukLogo,
                                        child: const LogoLagora(ukuran: 27, warna: Colors.white),
                                    ),
                                    const SizedBox(height: 22),
                                    Text(
                                        'Temukan barang\nlayak pakai di sekitarmu.',
                                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                            color: Colors.white,
                                            height: 1.15,
                                            fontWeight: FontWeight.bold,
                                        ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                        'Jual beli lokal yang lebih mudah bersama Lagora.',
                                        style: TextStyle(color: Color(0xFFD8E9DF), fontSize: 13),
                                    ),
                                ],
                            ),
                        ),
                        Expanded(
                            child: Container(
                                width: double.infinity,
                                decoration: const BoxDecoration(
                                    color: krem,
                                    borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                                ),
                                child: SingleChildScrollView(
                                    padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
                                    child: Form(
                                        key: _form,
                                        child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                                const Text(
                                                    'Selamat datang',
                                                    style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
                                                ),
                                                const SizedBox(height: 5),
                                                const Text(
                                                    'Masuk untuk melanjutkan.',
                                                    style: TextStyle(fontSize: 14, color: teksRedup),
                                                ),
                                                const SizedBox(height: 20),
                                                PilihPeran(
                                                    role: _role,
                                                    onChanged: (v) => setState(() => _role = v),
                                                ),
                                                const SizedBox(height: 16),
                                                FieldBerlabel(
                                                    label: 'Email',
                                                    controller: _email,
                                                    hint: 'contoh@email.com',
                                                    keyboard: TextInputType.emailAddress,
                                                    validator: (v) => v.isEmpty ? 'Email wajib diisi' : null,
                                                ),
                                                const SizedBox(height: 16),
                                                FieldBerlabel(
                                                    label: 'Kata sandi',
                                                    controller: _password,
                                                    hint: 'Masukkan kata sandi',
                                                    rahasia: true,
                                                    validator: (v) => v.isEmpty ? 'Kata sandi wajib diisi' : null,
                                                ),
                                                const SizedBox(height: 24),
                                                SizedBox(
                                                    width: double.infinity,
                                                    child: FilledButton(
                                                        onPressed: _login,
                                                        child: const Text('Masuk'),
                                                    ),
                                                ),
                                                const SizedBox(height: 8),
                                                if (_role != 'admin') Center(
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
                                                                            fontWeight: FontWeight.w700,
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
                        ),
                    ],
                ),
            ),
        );
    }
}
