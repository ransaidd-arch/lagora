import 'package:flutter/material.dart';

import 'login_screen.dart';

class RoleScreen extends StatelessWidget {
    const RoleScreen({super.key});

    Widget _pilihan(
        BuildContext context,
        String role,
        String judul,
        String teks,
        IconData ikon,
    ) {
        return Card(
            child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: Icon(ikon, size: 40),
                title: Text(judul),
                subtitle: Text(teks),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => LoginScreen(role: role)),
                ),
            ),
        );
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            body: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                        const Icon(Icons.recycling, size: 72, color: Color(0xFF14573A)),
                        const Text(
                            'Selamat datang di Lagora',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 32),
                        _pilihan(
                            context,
                            'pembeli',
                            'Pembeli',
                            'Cari dan beli barang bekas',
                            Icons.shopping_bag,
                        ),
                        _pilihan(
                            context,
                            'penjual',
                            'Penjual',
                            'Jual barang bekasmu',
                            Icons.storefront,
                        ),
                    ],
                ),
            ),
        );
    }
}
