import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'barang_list.dart';
import 'role_screen.dart';
import 'pesanan_list.dart';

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
        final judul = penjual
            ? ['Kelola Barang', 'Pesanan Masuk']
            : ['Lagora', 'Riwayat Pesanan'];
        return Scaffold(
            appBar: AppBar(
                title: Text(judul[_tab]),
                actions: [
                    IconButton(
                        onPressed: _logout,
                        icon: const Icon(Icons.logout),
                        tooltip: 'Keluar',
                    ),
                ],
            ),
            body: _tab == 0
                ? BarangList(penjual: penjual)
                : PesananList(penjual: penjual, userId: widget.user['id'] as int),
            bottomNavigationBar: NavigationBar(
                selectedIndex: _tab,
                onDestinationSelected: (i) => setState(() => _tab = i),
                destinations: [
                    NavigationDestination(
                        icon: const Icon(Icons.storefront),
                        label: penjual ? 'Barang' : 'Beranda',
                    ),
                    NavigationDestination(
                        icon: const Icon(Icons.receipt_long),
                        label: penjual ? 'Pesanan' : 'Riwayat',
                    ),
                ],
            ),
        );
    }
}
