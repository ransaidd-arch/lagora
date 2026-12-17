import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'role_screen.dart';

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
                        user == null ? const RoleScreen() : HomeScreen(user: user),
                ),
            );
        });
    }

    @override
    Widget build(BuildContext context) {
        return const Scaffold(
            backgroundColor: Color(0xFF14573A),
            body: Center(
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                        Icon(Icons.recycling, size: 96, color: Colors.white),
                        SizedBox(height: 16),
                        Text(
                            'Lagora',
                            style: TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                            ),
                        ),
                        Text(
                            'Barang lama bertemu pemilik baru',
                            style: TextStyle(color: Colors.white),
                        ),
                    ],
                ),
            ),
        );
    }
}
