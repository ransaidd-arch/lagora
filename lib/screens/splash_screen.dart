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
        return Scaffold(
            body: Container(
                decoration: const BoxDecoration(
                    gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF124B38), Color(0xFF072D23)],
                    ),
                ),
                child: Stack(
                    children: [
                        Positioned(
                            top: -95,
                            right: -70,
                            child: Container(
                                width: 280,
                                height: 280,
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: hijauMuda.withValues(alpha: 0.09),
                                ),
                            ),
                        ),
                        Positioned(
                            bottom: -130,
                            left: -80,
                            child: Container(
                                width: 330,
                                height: 330,
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: hijauMuda.withValues(alpha: 0.07),
                                ),
                            ),
                        ),
                        const Center(
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                    LogoLagora(ukuran: 42, warna: Colors.white),
                                    SizedBox(height: 12),
                                    Text(
                                        'Barang lama bertemu pemilik baru',
                                        style: TextStyle(color: Color(0xFFD8E9DF), fontSize: 14),
                                    ),
                                    SizedBox(height: 34),
                                    SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Color(0xFFB4D9C1),
                                        ),
                                    ),
                                ],
                            ),
                        ),
                    ],
                ),
            ),
        );
    }
}
