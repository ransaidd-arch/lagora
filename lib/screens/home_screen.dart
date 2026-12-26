import 'dart:ui';

import 'package:flutter/material.dart';

import '../widgets/avatar_user.dart';

import '../services/auth_service.dart';
import '../services/barang_service.dart';
import '../theme.dart';

import 'barang_list.dart';
import 'dashboard_screen.dart';
import 'pesanan_list.dart';
import 'profil_screen.dart';
import 'ulasan_list.dart';
import '../widgets/logo_lagora.dart';

class HomeScreen extends StatefulWidget {
    const HomeScreen({super.key, required this.user});

    final Map<String, Object?> user;

    @override
    State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
    int _tab = 0;
    String? _lokasi;
    late Map<String, Object?> _user = widget.user;

    Future<void> _pilihLokasi() async {
        final hasil = await showModalBottomSheet<String>(
            context: context,
            builder: (context) => SafeArea(
                child: ListView(
                    shrinkWrap: true,
                    children: [
                        for (final l in ['', ...daftarLokasi])
                            ListTile(
                                leading: const Icon(Icons.location_on_outlined),
                                title: Text(l.isEmpty ? 'Semua lokasi' : l),
                                trailing: (_lokasi ?? '') == l
                                    ? const Icon(Icons.check, color: hijauTua)
                                    : null,
                                onTap: () => Navigator.pop(context, l),
                            ),
                    ],
                ),
            ),
        );
        if (hasil == null || !mounted) return;
        setState(() => _lokasi = hasil.isEmpty ? null : hasil);
    }

    Widget _bawah(Widget menu) {
        return SafeArea(
            child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                        child: DecoratedBox(
                            decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(color: Colors.white, width: 1.2),
                            ),
                            child: MediaQuery.removePadding(
                                context: context,
                                removeBottom: true,
                                removeTop: true,
                                child: menu,
                            ),
                        ),
                    ),
                ),
            ),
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
            (
            'Jelajahi',
            Icons.explore_outlined,
            BarangList(
                penjual: false,
                lokasi: _lokasi,
                onResetLokasi: () => setState(() => _lokasi = null),
            ),
            ),
            ('Pesanan saya', Icons.receipt_long, PesananList(penjual: false, userId: id)),
            ('Profil', Icons.person_outline, ProfilScreen(user: _user)),
        ];

        return Scaffold(
            appBar: penjual
                ? AppBar(
                title: Text(menu[_tab].$1),
                actions: [
                    Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: IconButton(
                            tooltip: 'Profil',
                            icon: AvatarUser(
                                userId: _user['id'] as int,
                                nama: '${_user['nama']}',
                                radius: 17,
                            ),
                            onPressed: () async {
                                await Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => ProfilScreen(user: _user)),
                                );
                                final baru = await AuthService.currentUser();
                                if (mounted && baru != null) setState(() => _user = baru);
                            },
                        ),
                    ),
                ],
            )
                : _tab == 2
                ? null
                : AppBar(
                title: _tab == 0 ? const LogoLagora() : Text(menu[_tab].$1),
                actions: [
                    if (_tab == 0)
                        Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: TextButton.icon(
                                onPressed: _pilihLokasi,
                                icon: const Icon(Icons.location_on_outlined, size: 18),
                                label: Text('${_lokasi ?? 'Semua lokasi'} ▾'),
                            ),
                        ),
                ],
            ),
            extendBody: true,
            body: AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: KeyedSubtree(key: ValueKey(_tab), child: menu[_tab].$3),
            ),
            bottomNavigationBar: _bawah(
                NavigationBar(
                    height: 64,
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    animationDuration: const Duration(milliseconds: 500),
                    selectedIndex: _tab,
                    onDestinationSelected: (i) => setState(() => _tab = i),
                    destinations: [
                        for (final m in menu)
                            NavigationDestination(icon: Icon(m.$2), label: m.$1),
                    ],
                ),
            ),
        );
    }
}