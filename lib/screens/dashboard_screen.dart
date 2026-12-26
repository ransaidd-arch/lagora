import 'dart:io';

import 'package:flutter/material.dart';

import '../services/barang_service.dart';
import '../services/ringkasan_service.dart';
import '../services/ulasan_service.dart';
import '../theme.dart';
import '../widgets/badge_barang.dart';
import 'barang_form_screen.dart';
import 'ulasan_list.dart';

class DashboardScreen extends StatefulWidget {
    const DashboardScreen({super.key, required this.userId});

    final int userId;

    @override
    State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
    Map<String, int>? _hitung;
    Map<String, Object?>? _info;
    List<Map<String, Object?>> _barang = [];
    List<Map<String, Object?>> _ulasan = [];

    @override
    void initState() {
        super.initState();
        _muat();
    }

    Future<void> _muat() async {
        final hitung = await RingkasanService.hitung(widget.userId);
        final info = await UlasanService.info(widget.userId);
        final barang = await BarangService.daftar();
        final ulasan = await UlasanService.untukPenjual(widget.userId);
        if (!mounted) return;
        setState(() {
            _hitung = hitung;
            _info = info;
            _barang = barang;
            _ulasan = ulasan;
        });
    }

    Future<void> _form([Map<String, Object?>? barang]) async {
        await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => BarangFormScreen(barang: barang)),
        );
        _muat();
    }

    Future<void> _hapus(int id) async {
        final yakin = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
                title: const Text('Hapus barang?'),
                actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
                    FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus')),
                ],
            ),
        );
        if (yakin != true) return;
        final berhasil = await BarangService.hapus(id);
        if (!mounted) return;
        if (!berhasil) {
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('Barang sudah pernah dipesan')));
        }
        _muat();
    }

    static const _redup = TextStyle(fontSize: 12, color: teksRedup);
    static const _tebal = TextStyle(fontSize: 16, fontWeight: FontWeight.bold);

    Widget _kotak(String label, int nilai) {
        return Expanded(
            child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                    color: const Color(0xFFF3F4EF),
                    borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                    children: [
                        FittedBox(child: Text(label, style: _redup)),
                        Text('$nilai', style: _tebal),
                    ],
                ),
            ),
        );
    }

    Widget _kartuBarang(Map<String, Object?> b) {
        final foto = (b['foto_path'] as String?)?.split('|').first;
        final status = b['status_pesanan'] as String?;
        return Card(
            child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                        ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: SizedBox(
                                width: 80,
                                height: 110,
                                child: foto == null || foto.isEmpty
                                    ? const Icon(Icons.image)
                                    : Image.file(File(foto), fit: BoxFit.cover),
                            ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                    Row(
                                        children: [
                                            Expanded(child: Text('${b['nama']}', overflow: TextOverflow.ellipsis)),
                                            BadgeBarang(status: status),
                                        ],
                                    ),
                                    Text(rupiah(b['harga']), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                    if (status == null) ...[
                                        const SizedBox(height: 8),
                                        Row(
                                            children: [
                                                Expanded(
                                                    child: OutlinedButton(
                                                        onPressed: () => _form(b),
                                                        child: const Text('Edit'),
                                                    ),
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                    child: OutlinedButton(
                                                        style: OutlinedButton.styleFrom(
                                                            foregroundColor: const Color(0xFF9B2C1F),
                                                            backgroundColor: const Color(0xFFF8E9E4),
                                                        ),
                                                        onPressed: () => _hapus(b['id'] as int),
                                                        child: const Text('Hapus'),
                                                    ),
                                                ),
                                            ],
                                        ),
                                    ],
                                ],
                            ),
                        ),
                    ],
                ),
            ),
        );
    }

    @override
    Widget build(BuildContext context) {
        final h = _hitung;
        final info = _info;
        if (h == null || info == null) {
            return const Center(child: CircularProgressIndicator());
        }

        final rata = (info['rata'] as num?)?.toDouble();
        final totalPesanan = h['dipesan']! + h['dikonfirmasi']! + h['selesai']! + h['ditolak']!;
        return ListView(
            padding: const EdgeInsets.all(16) + EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
            children: [
                Card(
                    child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                            children: [
                                Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                        Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                                const Text('Penjual', style: _redup),
                                                Text('${info['nama']}', style: _tebal),
                                            ],
                                        ),
                                        Column(
                                            crossAxisAlignment: CrossAxisAlignment.end,
                                            children: [
                                                const Text('Total barang', style: _redup),
                                                Text('${h['barang']} barang', style: _tebal),
                                            ],
                                        ),
                                    ],
                                ),
                                const Divider(height: 24),
                                Row(
                                    children: [
                                        _kotak('Dipesan', h['dipesan']!),
                                        _kotak('Dikonfirmasi', h['dikonfirmasi']!),
                                        _kotak('Selesai', h['selesai']!),
                                    ],
                                ),
                                const SizedBox(height: 8),
                                Text('Total pesanan $totalPesanan • Ditolak ${h['ditolak']}', style: _redup),
                            ],
                        ),
                    ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                    onPressed: _form,
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah barang'),
                ),
                const SizedBox(height: 20),
                const Text('Barang di toko', style: _tebal),
                const SizedBox(height: 8),
                if (_barang.isEmpty) const Text('Belum ada barang'),
                for (final b in _barang) _kartuBarang(b),
                const SizedBox(height: 20),
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                        const Text('Ulasan Penjual', style: _tebal),
                        Text(rata == null ? '-' : '★ ${rata.toStringAsFixed(1)} (${info['jumlah']})'),
                    ],
                ),
                const SizedBox(height: 8),
                if (_ulasan.isEmpty) const Text('Belum ada ulasan'),
                for (final u in _ulasan.take(3)) KartuUlasan(ulasan: u),
            ],
        );
    }
}