import 'dart:io';

import 'package:flutter/material.dart';

import '../services/barang_service.dart';
import '../services/pesanan_service.dart';
import '../theme.dart';
import '../widgets/badge_pesanan.dart';
import '../widgets/baris_info.dart';
import '../widgets/kosong.dart';
import 'pesanan_detail_screen.dart';
import 'ulasan_form_screen.dart';

class PesananList extends StatefulWidget {
    const PesananList({super.key, required this.penjual, required this.userId});

    final bool penjual;
    final int userId;

    @override
    State<PesananList> createState() => _PesananListState();
}

class _PesananListState extends State<PesananList> {
    List<Map<String, Object?>>? _data;

    @override
    void initState() {
        super.initState();
        _muat();
    }

    Future<void> _muat() async {
        final data = await PesananService.daftar(widget.userId, widget.penjual);
        if (mounted) setState(() => _data = data);
    }

    Future<void> _buka(Widget layar) async {
        await Navigator.push(context, MaterialPageRoute(builder: (_) => layar));
        _muat();
    }

    Widget _foto(String? path) {
        return ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: path == null
                ? Container(
                width: 88,
                height: 88,
                color: const Color(0xFFEFF2EC),
                child: const Icon(Icons.image, color: teksRedup),
            )
                : Image.file(File(path), width: 88, height: 88, fit: BoxFit.cover),
        );
    }

    Widget _bagianUlasan(Map<String, Object?> p) {
        if (p['ulasan_id'] != null) {
            return const Row(
                children: [
                    Icon(Icons.check_circle_outline, size: 18, color: hijauTua),
                    SizedBox(width: 6),
                    Text('Kamu sudah memberi ulasan', style: TextStyle(fontSize: 13)),
                ],
            );
        }
        return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
                Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: const Color(0xFFEFF2EC),
                        borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                        'Belum ada ulasan untuk pesanan ini. Bagikan pengalaman COD kamu bersama ${p['penjual']}.',
                        style: const TextStyle(color: teksRedup),
                    ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                    onPressed: () => _buka(UlasanFormScreen(pesananId: p['id'] as int)),
                    icon: const Icon(Icons.star_border),
                    label: const Text('Beri ulasan'),
                ),
            ],
        );
    }

    Widget _kartu(Map<String, Object?> p) {
        final status = '${p['status']}';
        final foto = (p['foto_path'] as String?)?.split('|').first;
        return Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
                onTap: () => _buka(
                    PesananDetailScreen(id: p['id'] as int, penjual: widget.penjual),
                ),
                child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                            Row(
                                children: [
                                    const Text(
                                        'Transaksi COD',
                                        style: TextStyle(fontSize: 13, color: teksRedup),
                                    ),
                                    const Spacer(),
                                    BadgePesanan(status: status),
                                ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                    _foto(foto),
                                    const SizedBox(width: 12),
                                    Expanded(
                                        child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                                Text(
                                                    '${p['barang']}',
                                                    maxLines: 2,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                        fontSize: 16,
                                                        fontWeight: FontWeight.w600,
                                                    ),
                                                ),
                                                Text(
                                                    rupiah(p['harga_sepakat']),
                                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                                ),
                                                BarisInfo(
                                                    ikon: Icons.person_outline,
                                                    label: widget.penjual ? 'Pembeli' : 'Penjual',
                                                    nilai: '${widget.penjual ? p['pembeli'] : p['penjual']}',
                                                ),
                                                BarisInfo(
                                                    ikon: Icons.location_on_outlined,
                                                    label: 'Lokasi COD',
                                                    nilai: '${p['lokasi_cod']}',
                                                ),
                                            ],
                                        ),
                                    ),
                                ],
                            ),
                            if (!widget.penjual && status == 'selesai') ...[
                                const Divider(height: 28),
                                _bagianUlasan(p),
                            ],
                        ],
                    ),
                ),
            ),
        );
    }

    @override
    Widget build(BuildContext context) {
        final data = _data;
        if (data == null) return const Center(child: CircularProgressIndicator());
        if (data.isEmpty) {
            return const Kosong(
                ikon: Icons.receipt_long,
                judul: 'Belum ada pesanan',
                teks: 'Pesanan yang dibuat akan muncul di sini.',
            );
        }
        return ListView(
            padding: const EdgeInsets.all(16) + EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
            children: data.map(_kartu).toList(),
        );
    }
}