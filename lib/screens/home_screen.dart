import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'barang_list.dart';
import 'dashboard_screen.dart';
import 'pesanan_list.dart';
import 'role_screen.dart';
import 'ulasan_list.dart';

class HomeScreen extends StatefulWidget {
    const HomeScreen({super.key, required this.user});

    final Map<String, Object?> user;

    @override
    State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
    int _tab = 0;

    Future<void> _logout() async {
        final yakin = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
                title: const Text('Keluar?'),
                actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Batal'),
                    ),
                    FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Keluar'),
                    ),
                ],
            ),
        );
        if (yakin != true) return;

        await AuthService.logout();
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const RoleScreen()),
                (_) => false,
        );
    }

    @override
    Widget build(BuildContext context) {
        final penjual = widget.user['role'] == 'penjual';
        final id = widget.user['id'] as int;

        final menu = penjual
            ? [
            ('Dashboard', Icons.dashboard, DashboardScreen(userId: id)),
            ('Barang', Icons.storefront, const BarangList(penjual: true)),
            ('Pesanan', Icons.receipt_long, PesananList(penjual: true, userId: id)),
            ('Ulasan', Icons.star, UlasanList(penjualId: id, bisaBalas: true)),
        ]
            : [
            ('Lagora', Icons.storefront, const BarangList(penjual: false)),
            ('Riwayat', Icons.receipt_long, PesananList(penjual: false, userId: id)),
        ];

        return Scaffold(
            appBar: AppBar(
                title: Text(menu[_tab].$1),
                actions: [
                    IconButton(
                        onPressed: _logout,
                        icon: const Icon(Icons.logout),
                        tooltip: 'Keluar',
                    ),
                ],
            ),
            body: menu[_tab].$3,
            bottomNavigationBar: NavigationBar(
                selectedIndex: _tab,
                onDestinationSelected: (i) => setState(() => _tab = i),
                destinations: [
                    for (final m in menu)
                        NavigationDestination(icon: Icon(m.$2), label: m.$1),
                ],
            ),
        );
    }
}