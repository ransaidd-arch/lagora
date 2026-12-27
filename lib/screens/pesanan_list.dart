import 'package:flutter/material.dart';

import '../services/barang_service.dart';
import '../services/pesanan_service.dart';
import '../theme.dart';
import '../widgets/badge_pesanan.dart';
import '../widgets/baris_info.dart';
import '../widgets/gambar_barang.dart';
import '../widgets/kosong.dart';
import 'pesanan_detail_screen.dart';
import 'ulasan_form_screen.dart';

class PesananList extends StatefulWidget {
    const PesananList({super.key, required this.penjual, required this.userId, this.onBukaFaq});

    final bool penjual;
    final int userId;
    final VoidCallback? onBukaFaq;

    @override
    State<PesananList> createState() => _PesananListState();
}

class _PesananListState extends State<PesananList> {
    List<Map<String, Object?>>? _data;
    String _filter = 'semua';

    static const _filterStatus = ['semua', 'dipesan', 'dikonfirmasi', 'selesai', 'ditolak'];

    String _labelStatus(String status) => switch (status) {
        'semua' => 'Semua',
        'dipesan' => 'Dipesan',
        'dikonfirmasi' => 'Dikonfirmasi',
        'selesai' => 'Selesai',
        _ => 'Ditolak',
    };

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

    Widget _foto(String? path, {double ukuran = 88}) {
        return ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: path == null
                ? Container(
                width: ukuran,
                height: ukuran,
                color: const Color(0xFFDCEBDD),
                child: const Icon(Icons.image, color: teksRedup),
            )
                : SizedBox(width: ukuran, height: ukuran, child: gambarBarang(path)),
        );
    }

    Widget _headerPembeli() {
        return SafeArea(
            bottom: false,
            child: Container(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                decoration: const BoxDecoration(
                    color: Color(0xFF1B4332),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                        const Expanded(
                            child: Text(
                                'Pesanan saya',
                                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                            ),
                        ),
                        Material(
                            color: const Color(0xFF2D6A4F),
                            borderRadius: BorderRadius.circular(15),
                            child: IconButton(
                                tooltip: 'Bantuan',
                                onPressed: widget.onBukaFaq,
                                icon: const Icon(Icons.help_outline, color: Colors.white),
                            ),
                        ),
                    ]),
                    const SizedBox(height: 8),
                    SizedBox(
                        height: 34,
                        child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                                for (final status in _filterStatus)
                                    Padding(
                                        padding: const EdgeInsets.only(right: 7),
                                        child: ChoiceChip(
                                            label: Text(_labelStatus(status)),
                                            selected: _filter == status,
                                            showCheckmark: false,
                                            labelStyle: TextStyle(
                                                color: _filter == status ? teksUtama : Colors.white,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                            ),
                                            backgroundColor: const Color(0xFF2D6A4F),
                                            selectedColor: const Color(0xFF95D5B2),
                                            side: BorderSide.none,
                                            padding: const EdgeInsets.symmetric(horizontal: 3),
                                            onSelected: (_) => setState(() => _filter = status),
                                        ),
                                    ),
                            ],
                        ),
                    ),
                ]),
            ),
        );
    }

    Widget _kartuPembeli(Map<String, Object?> p) {
        final foto = (p['foto_path'] as String?)?.split('|').first;
        return Card(
            margin: const EdgeInsets.only(bottom: 10),
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => _buka(PesananDetailScreen(id: p['id'] as int, penjual: false)),
                child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            _foto(foto, ukuran: 68),
                            const SizedBox(width: 10),
                            Expanded(child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                    BadgePesanan(status: '${p['status']}'),
                                    const SizedBox(height: 4),
                                    Text(
                                        '${p['barang']}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                                    ),
                                    Text(
                                        rupiah(p['harga_sepakat']),
                                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: hijauTua),
                                    ),
                                ],
                            )),
                        ]),
                        const Divider(height: 18, color: Color(0xFFE6ECE7)),
                        Row(children: [
                            const Icon(Icons.person_outline, size: 15, color: Color(0xFF2D6A4F)),
                            const SizedBox(width: 7),
                            const Text('Penjual: ', style: TextStyle(fontSize: 11, color: teksRedup)),
                            Expanded(child: Text(
                                '${p['penjual']}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 11, color: teksUtama),
                            )),
                        ]),
                        const SizedBox(height: 3),
                        Row(children: [
                            const Icon(Icons.location_on_outlined, size: 15, color: Color(0xFF2D6A4F)),
                            const SizedBox(width: 7),
                            const Text('Lokasi COD: ', style: TextStyle(fontSize: 11, color: teksRedup)),
                            Expanded(child: Text(
                                '${p['lokasi_cod']}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 11, color: teksUtama),
                            )),
                        ]),
                        if ('${p['status']}' == 'selesai') ...[
                            const Divider(height: 20, color: Color(0xFFE6ECE7)),
                            _bagianUlasan(p),
                        ],
                    ]),
                ),
            ),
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
        if (!widget.penjual) {
            final tampil = _filter == 'semua'
                ? data
                : data.where((pesanan) => pesanan['status'] == _filter).toList();
            return ColoredBox(
                color: const Color(0xFF1B4332),
                child: Column(children: [
                _headerPembeli(),
                Expanded(
                    child: ColoredBox(
                        color: krem,
                        child: tampil.isEmpty
                            ? Center(
                                child: Text(
                                    data.isEmpty ? 'Pesanan yang dibuat akan muncul di sini.' : 'Belum ada pesanan ${_labelStatus(_filter).toLowerCase()}.',
                                    style: const TextStyle(color: teksRedup),
                                    textAlign: TextAlign.center,
                                ),
                            )
                            : ListView.builder(
                                padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
                                itemCount: tampil.length,
                                itemBuilder: (_, index) => _kartuPembeli(tampil[index]),
                            ),
                    ),
                ),
                ]),
            );
        }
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
