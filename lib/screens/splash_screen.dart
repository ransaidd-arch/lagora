import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/logo_lagora.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
    const SplashScreen({super.key, this.user});

    final Map<String, Object?>? user;

    @override
    State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
    @override
    void initState() {
        super.initState();
        Future.delayed(const Duration(seconds: 2), () {
            if (!mounted) return;
            final user = widget.user;
            Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        user == null ? const LoginScreen() : HomeScreen(user: user),
                ),
            );
        });
    }

    @override
    Widget build(BuildContext context) {
        return const Scaffold(
            body: Center(
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                        LogoLagora(ukuran: 40),
                        SizedBox(height: 8),
                        Text(
                            'Barang lama bertemu pemilik baru',
                            style: TextStyle(color: teksRedup),
                        ),
                    ],
                ),
            ),
        );
    }
}
