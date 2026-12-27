import 'dart:async';
import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../widgets/avatar_user.dart';

import '../services/auth_service.dart';
import '../services/barang_service.dart';
import '../services/pesanan_service.dart';
import '../services/ulasan_service.dart';
import '../theme.dart';

import 'barang_list.dart';
import 'dashboard_screen.dart';
import 'pesanan_list.dart';
import 'profil_screen.dart';
import 'ulasan_list.dart';
import '../widgets/logo_lagora.dart';
import 'admin_screen.dart';
import 'faq_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
    const HomeScreen({super.key, required this.user});

    final Map<String, Object?> user;

    @override
    State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
    int _tab = 0;
    String? _lokasi;
    late Map<String, Object?> _user = widget.user;
    Timer? _timerNotifikasi;
    bool _memeriksaNotifikasi = false;
    int _badgePesanan = 0;
    int _badgeUlasan = 0;
    int _badgeAdmin = 0;

    String get _kunciNotifikasi => '${_user['role']}_${_user['id']}';

    @override
    void initState() {
        super.initState();
        WidgetsBinding.instance.addObserver(this);
        _muatBadge();
        _timerNotifikasi = Timer.periodic(const Duration(seconds: 6), (_) => _muatBadge());
    }

    @override
    void didChangeAppLifecycleState(AppLifecycleState state) {
        if (state == AppLifecycleState.resumed) _muatBadge();
    }

    Map<int, String> _bacaStatus(String? teks) {
        if (teks == null) return {};
        try {
            final data = jsonDecode(teks) as Map<String, dynamic>;
            return data.map((id, status) => MapEntry(int.parse(id), '$status'));
        } catch (_) {
            return {};
        }
    }

    String _simpanStatus(Map<int, String> status) =>
        jsonEncode(status.map((id, value) => MapEntry('$id', value)));

    Map<int, String> _statusPesanan(List<Map<String, Object?>> data) => {
        for (final pesanan in data) pesanan['id'] as int: '${pesanan['status']}',
    };

    Future<void> _muatBadge() async {
        if (_memeriksaNotifikasi) return;
        _memeriksaNotifikasi = true;
        try {
            final prefs = await SharedPreferences.getInstance();
            final role = '${_user['role']}';
            final id = _user['id'] as int;
            var badgePesanan = 0;
            var badgeUlasan = 0;
            var badgeAdmin = 0;

            if (role == 'pembeli' || role == 'penjual') {
                final data = await PesananService.daftar(id, role == 'penjual');
                final terkini = _statusPesanan(data);
                final kunci = 'badge_pesanan_$_kunciNotifikasi';
                final tersimpan = prefs.getString(kunci);
                if (tersimpan == null) {
                    await prefs.setString(kunci, _simpanStatus(terkini));
                } else {
                    final terlihat = _bacaStatus(tersimpan);
                    badgePesanan = terkini.entries
                        .where((pesanan) => role == 'penjual'
                            ? !terlihat.containsKey(pesanan.key)
                            : terlihat[pesanan.key] != pesanan.value)
                        .length;
                }
            }

            if (role == 'penjual') {
                final ulasan = await UlasanService.untukPenjual(id);
                final kunci = 'badge_ulasan_$_kunciNotifikasi';
                final terakhirTerlihat = prefs.getInt(kunci);
                final ids = ulasan.map((item) => item['id'] as int).toList();
                if (terakhirTerlihat == null) {
                    await prefs.setInt(kunci, ids.isEmpty ? 0 : ids.reduce((a, b) => a > b ? a : b));
                } else {
                    badgeUlasan = ids.where((ulasanId) => ulasanId > terakhirTerlihat).length;
                }
            }

            if (role == 'admin') {
                final menunggu = await AuthService.daftarPenjual(status: 'menunggu');
                final kunci = 'badge_admin_$_kunciNotifikasi';
                final tersimpan = prefs.getString(kunci);
                final terlihat = tersimpan == null
                    ? <int>{}
                    : (jsonDecode(tersimpan) as List).map((id) => id as int).toSet();
                final ids = menunggu.map((akun) => akun['id'] as int).toSet();
                if (tersimpan == null) {
                    await prefs.setString(kunci, jsonEncode(ids.toList()));
                } else {
                    badgeAdmin = ids.difference(terlihat).length;
                }
            }

            if (!mounted) return;
            if (_badgePesanan != badgePesanan ||
                _badgeUlasan != badgeUlasan ||
                _badgeAdmin != badgeAdmin) {
                setState(() {
                    _badgePesanan = badgePesanan;
                    _badgeUlasan = badgeUlasan;
                    _badgeAdmin = badgeAdmin;
                });
            }
        } catch (_) {
            // Navigasi tetap berfungsi jika pembacaan data notifikasi gagal.
        } finally {
            _memeriksaNotifikasi = false;
        }
    }

    Future<void> _tandaiPesananDibaca(bool penjual) async {
        final data = await PesananService.daftar(_user['id'] as int, penjual);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
            'badge_pesanan_$_kunciNotifikasi',
            _simpanStatus(_statusPesanan(data)),
        );
        if (mounted) setState(() => _badgePesanan = 0);
    }

    Future<void> _tandaiUlasanDibaca() async {
        final ulasan = await UlasanService.untukPenjual(_user['id'] as int);
        final ids = ulasan.map((item) => item['id'] as int).toList();
        final terakhir = ids.isEmpty ? 0 : ids.reduce((a, b) => a > b ? a : b);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('badge_ulasan_$_kunciNotifikasi', terakhir);
        if (mounted) setState(() => _badgeUlasan = 0);
    }

    Future<void> _tandaiAdminDibaca() async {
        final menunggu = await AuthService.daftarPenjual(status: 'menunggu');
        final ids = menunggu.map((akun) => akun['id'] as int).toList();
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('badge_admin_$_kunciNotifikasi', jsonEncode(ids));
        if (mounted) setState(() => _badgeAdmin = 0);
    }

    Widget _ikonDenganBadge(IconData ikon, int jumlah) {
        return Stack(
            clipBehavior: Clip.none,
            children: [
                Icon(ikon),
                if (jumlah > 0)
                    Positioned(
                        right: -10,
                        top: -7,
                        child: Container(
                            constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                            decoration: BoxDecoration(
                                color: const Color(0xFFE53935),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.white, width: 1.5),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                                jumlah > 99 ? '99+' : '$jumlah',
                                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                        ),
                    ),
            ],
        );
    }

    @override
    void dispose() {
        _timerNotifikasi?.cancel();
        WidgetsBinding.instance.removeObserver(this);
        super.dispose();
    }

    Future<void> _pilihLokasi() async {
        final daftar = await muatDaftarLokasi();
        if (!mounted) return;
        final hasil = await showModalBottomSheet<String>(
            context: context,
            isScrollControlled: true,
            builder: (context) => _PilihLokasiSheet(daftar: daftar, lokasi: _lokasi),
        );
        if (hasil == null || !mounted) return;
        setState(() => _lokasi = hasil.isEmpty ? null : hasil);
    }

    Future<void> _logout() async {
        await AuthService.logout();
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
            (_) => false,
        );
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
        final admin = widget.user['role'] == 'admin';
        final id = widget.user['id'] as int;

        final menu = admin
            ? [
                ('Verifikasi penjual', Icons.admin_panel_settings_outlined, const AdminScreen()),
                (
                    'Data Penjual',
                    Icons.groups_outlined,
                    const AdminScreen(filterAwal: 'semua', semuaData: true),
                ),
            ]
            : penjual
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
                onPilihLokasi: _pilihLokasi,
                onBukaFaq: () => bukaFaq(context),
            ),
            ),
            (
                'Pesanan saya',
                Icons.receipt_long,
                PesananList(
                    penjual: false,
                    userId: id,
                    onBukaFaq: () => bukaFaq(context),
                ),
            ),
            ('Profil', Icons.person_outline, ProfilScreen(user: _user)),
        ];

        return Scaffold(
            appBar: penjual || admin
                ? AppBar(
                title: Text(menu[_tab].$1),
                actions: [
                    if (penjual)
                        IconButton(
                            tooltip: 'FAQ',
                            icon: const Icon(Icons.help_outline),
                            onPressed: () => bukaFaq(context),
                        ),
                    if (admin)
                        IconButton(
                            tooltip: 'Keluar',
                            icon: const Icon(Icons.logout),
                            onPressed: _logout,
                        ),
                    if (penjual)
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
                : _tab == 0 || _tab == 1 || _tab == 2
                ? null
                : AppBar(
                title: Text(menu[_tab].$1),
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
                    IconButton(
                        tooltip: 'FAQ',
                        icon: const Icon(Icons.help_outline),
                        onPressed: () => bukaFaq(context),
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
                    onDestinationSelected: (i) {
                        setState(() => _tab = i);
                        if (admin && i == 0) {
                            _tandaiAdminDibaca();
                        } else if (penjual && i == 2) {
                            _tandaiPesananDibaca(true);
                        } else if (penjual && i == 3) {
                            _tandaiUlasanDibaca();
                        } else if (!penjual && !admin && i == 1) {
                            _tandaiPesananDibaca(false);
                        }
                    },
                    destinations: [
                        for (var i = 0; i < menu.length; i++)
                            NavigationDestination(
                                icon: _ikonDenganBadge(
                                    menu[i].$2,
                                    admin && i == 0
                                        ? _badgeAdmin
                                        : penjual && i == 2
                                            ? _badgePesanan
                                            : penjual && i == 3
                                                ? _badgeUlasan
                                                : !penjual && !admin && i == 1
                                                    ? _badgePesanan
                                                    : 0,
                                ),
                                selectedIcon: _ikonDenganBadge(
                                    menu[i].$2,
                                    admin && i == 0
                                        ? _badgeAdmin
                                        : penjual && i == 2
                                            ? _badgePesanan
                                            : penjual && i == 3
                                                ? _badgeUlasan
                                                : !penjual && !admin && i == 1
                                                    ? _badgePesanan
                                                    : 0,
                                ),
                                label: menu[i].$1,
                            ),
                    ],
                ),
            ),
        );
    }
}

class _PilihLokasiSheet extends StatefulWidget {
    const _PilihLokasiSheet({required this.daftar, required this.lokasi});
    final List<String> daftar;
    final String? lokasi;

    @override
    State<_PilihLokasiSheet> createState() => _PilihLokasiSheetState();
}

class _PilihLokasiSheetState extends State<_PilihLokasiSheet> {
    final _cari = TextEditingController();

    @override
    void dispose() {
        _cari.dispose();
        super.dispose();
    }

    @override
    Widget build(BuildContext context) {
        final kata = _cari.text.trim().toLowerCase();
        final hasil = widget.daftar.where((lokasi) => lokasi.toLowerCase().contains(kata)).toList();
        return SafeArea(
            child: Padding(
                padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
                child: SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.78,
                    child: Column(children: [
                        Padding(
                            padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
                            child: TextField(
                                controller: _cari,
                                autofocus: true,
                                decoration: InputDecoration(
                                    labelText: 'Cari kota atau kabupaten',
                                    prefixIcon: const Icon(Icons.search),
                                    suffixIcon: _cari.text.isEmpty ? null : IconButton(
                                        onPressed: () { _cari.clear(); setState(() {}); },
                                        icon: const Icon(Icons.close),
                                    ),
                                ),
                                onChanged: (_) => setState(() {}),
                            ),
                        ),
                        ListTile(
                            leading: const Icon(Icons.public),
                            title: const Text('Semua lokasi'),
                            trailing: widget.lokasi == null ? const Icon(Icons.check, color: hijauTua) : null,
                            onTap: () => Navigator.pop(context, ''),
                        ),
                        Expanded(
                            child: hasil.isEmpty
                                ? const Center(child: Text('Lokasi tidak ditemukan'))
                                : ListView.builder(
                                    itemCount: hasil.length,
                                    itemBuilder: (context, index) {
                                        final lokasi = hasil[index];
                                        return ListTile(
                                            leading: const Icon(Icons.location_on_outlined),
                                            title: Text(lokasi),
                                            trailing: widget.lokasi == lokasi ? const Icon(Icons.check, color: hijauTua) : null,
                                            onTap: () => Navigator.pop(context, lokasi),
                                        );
                                    },
                                ),
                        ),
                    ]),
                ),
            ),
        );
    }
}
