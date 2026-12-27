import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../services/barang_service.dart';
import '../services/pesanan_service.dart';
import '../services/ulasan_service.dart';
import '../theme.dart';
import '../widgets/badge_pesanan.dart';
import '../widgets/badge_barang.dart';
import '../widgets/gambar_barang.dart';
import '../widgets/lihat_foto.dart';
import 'ulasan_form_screen.dart';

class PesananDetailScreen extends StatefulWidget {
    const PesananDetailScreen({super.key, required this.id, required this.penjual});

    final int id;
    final bool penjual;

    @override
    State<PesananDetailScreen> createState() => _PesananDetailScreenState();
}

class _PesananDetailScreenState extends State<PesananDetailScreen> {
    Map<String, Object?>? _data;
    Map<String, Object?>? _ulasan;
    String? _buktiBaru;

    @override
    void initState() {
        super.initState();
        _muat();
    }

    Future<void> _muat() async {
        final data = await PesananService.detail(widget.id);
        final ulasan = await UlasanService.dariPesanan(widget.id);
        if (mounted) {
            setState(() {
                _data = data;
                _ulasan = ulasan;
            });
        }
    }

    Future<void> _ubah(String judul, String dari, String ke) async {
        final yakin = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
                title: Text('$judul pesanan?'),
                actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Batal'),
                    ),
                    FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: Text(judul),
                    ),
                ],
            ),
        );
        if (yakin != true) return;

        await PesananService.ubahStatus(widget.id, dari, ke);
        _muat();
    }

    Future<void> _unggah(ImageSource sumber) async {
        final file = await ImagePicker().pickImage(
            source: sumber,
            maxWidth: 1024,
            imageQuality: 80,
        );
        if (file == null) return;

        final folder = await getApplicationDocumentsDirectory();
        final tujuan = p.join(folder.path, p.basename(file.path));
        await File(file.path).copy(tujuan);
        if (mounted) setState(() => _buktiBaru = tujuan);
    }

    Future<void> _kirimBukti() async {
        await PesananService.simpanBukti(widget.id, _buktiBaru!);
        if (!mounted) return;
        setState(() => _buktiBaru = null);
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Bukti berhasil dikirim')),
        );
        _muat();
    }

    List<Widget> _aksi(String status, String? bukti) {
        if (widget.penjual && status == 'dipesan') {
            return [
                FilledButton(
                    onPressed: () => _ubah('Konfirmasi', 'dipesan', 'dikonfirmasi'),
                    child: const Text('Konfirmasi'),
                ),
                OutlinedButton(
                    onPressed: () => _ubah('Tolak', 'dipesan', 'ditolak'),
                    child: const Text('Tolak'),
                ),
            ];
        }
        if (widget.penjual && status == 'dikonfirmasi') {
            return [
                if (bukti == null) const Text('Menunggu bukti dari pembeli'),
                FilledButton(
                    onPressed: bukti == null
                        ? null
                        : () => _ubah('Selesaikan', 'dikonfirmasi', 'selesai'),
                    child: const Text('Selesaikan Pesanan'),
                ),
            ];
        }
        if (!widget.penjual && status == 'dikonfirmasi') {
            if (_buktiBaru != null) {
                return [
                    const Text('Pratinjau bukti baru'),
                    GestureDetector(
                        onTap: () => _lihatFoto(_buktiBaru!),
                        child: Image.file(File(_buktiBaru!), height: 250),
                    ),
                    FilledButton(
                        onPressed: _kirimBukti,
                        child: const Text('Kirim Bukti'),
                    ),
                    OutlinedButton(
                        onPressed: () => setState(() => _buktiBaru = null),
                        child: const Text('Batal'),
                    ),
                ];
            }
            return [
                if (bukti != null) const Text('Bukti sudah terkirim, menunggu penjual'),
                FilledButton.icon(
                    onPressed: () => _unggah(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: Text(bukti == null ? 'Foto Bukti' : 'Ganti dengan Kamera'),
                ),
                OutlinedButton.icon(
                    onPressed: () => _unggah(ImageSource.gallery),
                    icon: const Icon(Icons.photo),
                    label: Text(bukti == null ? 'Bukti dari Galeri' : 'Ganti dari Galeri'),
                ),
            ];
        }
        return [];
    }

    Future<void> _editUlasan(Map<String, Object?> ulasan) async {
        await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => UlasanFormScreen(ulasan: ulasan)),
        );
        _muat();
    }

    Future<void> _hapusUlasan(int id) async {
        final yakin = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
                title: const Text('Hapus ulasan?'),
                actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Batal'),
                    ),
                    FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Hapus'),
                    ),
                ],
            ),
        );
        if (yakin != true) return;

        await UlasanService.hapus(id);
        _muat();
    }

    Widget _gelembung(String teks, Color warna) {
        return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: warna, borderRadius: BorderRadius.circular(12)),
            child: Text(teks),
        );
    }

    List<Widget> _bagianUlasan(String status) {
        final u = _ulasan;
        if (u != null) {
            return [
                const Text('Ulasan untuk penjual', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                    children: [
                        for (var i = 1; i <= 5; i++)
                            Icon(
                                i <= (u['rating'] as int) ? Icons.star_rounded : Icons.star_outline_rounded,
                                color: const Color(0xFFF4B400),
                                size: 28,
                            ),
                        const SizedBox(width: 8),
                        Text('${u['rating']}/5', style: const TextStyle(color: teksRedup)),
                    ],
                ),
                const SizedBox(height: 12),
                _gelembung('${u['komentar']}', krem),
                if (u['balasan'] != null) ...[
                    const SizedBox(height: 8),
                    _gelembung('Balasan penjual: ${u['balasan']}', hijauMuda.withValues(alpha: 0.35)),
                ],
                if (!widget.penjual && u['balasan'] != null)
                    const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text(
                            '🔒 Ulasan terkunci karena sudah dibalas penjual',
                            style: TextStyle(fontSize: 12, color: teksRedup),
                        ),
                    ),
                if (!widget.penjual && u['balasan'] == null) ...[
                    const SizedBox(height: 12),
                    Row(
                        children: [
                            Expanded(
                                child: OutlinedButton.icon(
                                    onPressed: () => _editUlasan(u),
                                    icon: const Icon(Icons.edit_outlined, size: 18),
                                    label: const Text('Edit'),
                                ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                                child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF9B2C1F)),
                                    onPressed: () => _hapusUlasan(u['id'] as int),
                                    icon: const Icon(Icons.delete_outline, size: 18),
                                    label: const Text('Hapus'),
                                ),
                            ),
                        ],
                    ),
                ],
            ];
        }
        if (!widget.penjual && status == 'selesai') {
            return [
                FilledButton(
                    onPressed: () async {
                        await Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => UlasanFormScreen(pesananId: widget.id),
                            ),
                        );
                        _muat();
                    },
                    child: const Text('Nilai Penjual'),
                ),
            ];
        }
        return [];
    }

    void _lihatFoto(String path) {
        Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => LihatFoto(foto: [path], awal: 0)),
        );
    }

    Widget _kartuBukti(String path) {
        return Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                    const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                            'Bukti transaksi',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                    ),
                    GestureDetector(
                        onTap: () => _lihatFoto(path),
                        child: Image.file(File(path), height: 260, width: double.infinity, fit: BoxFit.cover),
                    ),
                ],
            ),
        );
    }

    Widget _info(IconData ikon, String teks, Color warna) {
        return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: warna, borderRadius: BorderRadius.circular(16)),
            child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                    Icon(ikon, color: hijauTua),
                    const SizedBox(width: 12),
                    Expanded(child: Text(teks)),
                ],
            ),
        );
    }

    Widget _data2(IconData ikon, String label, String nilai) {
        return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
                children: [
                    Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                            color: hijauMuda.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(ikon, size: 20, color: hijauTua),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                                Text(label, style: const TextStyle(fontSize: 12, color: teksRedup)),
                                const SizedBox(height: 2),
                                Text(nilai, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                            ],
                        ),
                    ),
                ],
            ),
        );
    }

    Widget _hargaSepakat(Object? harga) {
        return Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: hijauTua, borderRadius: BorderRadius.circular(14)),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                    const Text('Harga disepakati', style: TextStyle(fontSize: 12, color: Colors.white70)),
                    const SizedBox(height: 4),
                    Text(
                        rupiah(harga),
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                ],
            ),
        );
    }

    @override
    Widget build(BuildContext context) {
        final d = _data;
        final foto = (d?['foto_path'] as String?)?.split('|').first;
        final aksi = d == null
            ? <Widget>[]
            : _aksi('${d['status']}', d['bukti_path'] as String?);
        final ulasan = d == null ? <Widget>[] : _bagianUlasan('${d['status']}');
        return Scaffold(
            appBar: AppBar(
                titleSpacing: 0,
                title: const Text(
                    'Detail pesanan',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
            ),
            body: d == null
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                    if (d['status'] == 'selesai') ...[
                        _info(
                            Icons.check_circle,
                            widget.penjual
                                ? 'Transaksi COD selesai. Uang tunai telah diterima.\nPembeli kini dapat memberi ulasan di halaman Pesanan saya.'
                                : 'Transaksi COD selesai.\nKamu bisa memberi ulasan untuk penjual.',
                            hijauMuda.withValues(alpha: 0.45),
                        ),
                        const SizedBox(height: 12),
                    ],
                    Card(
                        child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                    ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: foto == null
                                            ? Container(width: 88, height: 110, color: const Color(0xFFEFF2EC))
                                            : SizedBox(
                                                width: 88,
                                                height: 110,
                                                child: gambarBarang(foto),
                                            ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                        child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                                Text('${d['barang']}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                                                const SizedBox(height: 12),
                                                Row(
                                                    children: [
                                                        const Expanded(child: Text('Status barang', style: TextStyle(fontSize: 13, color: teksRedup))),
                                                        BadgeBarang(status: d['status'] == 'ditolak' ? null : '${d['status']}'),
                                                    ],
                                                ),
                                                const SizedBox(height: 8),
                                                Row(
                                                    children: [
                                                        const Expanded(child: Text('Status pesanan', style: TextStyle(fontSize: 13, color: teksRedup))),
                                                        BadgePesanan(status: '${d['status']}'),
                                                    ],
                                                ),
                                            ],
                                        ),
                                    ),
                                ],
                            ),
                        ),
                    ),
                    const SizedBox(height: 12),
                    const Text('Detail transaksi', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Card(
                        child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                                children: [
                                    _hargaSepakat(d['harga_sepakat']),
                                    _data2(
                                        Icons.person_outline,
                                        widget.penjual ? 'Pembeli' : 'Penjual',
                                        widget.penjual ? '${d['pembeli']}' : '${d['penjual']}',
                                    ),
                                    _data2(Icons.location_on_outlined, 'Lokasi COD', '${d['lokasi_cod']}'),
                                    _data2(Icons.schedule, 'Jadwal COD', '${d['jadwal_cod']}'),
                                    _data2(Icons.event_outlined, 'Tanggal pesan', '${d['tanggal']}'),
                                ],
                            ),
                        ),
                    ),
                    const SizedBox(height: 12),
                    if (widget.penjual && d['status'] == 'selesai') ...[
                        _info(
                            Icons.info_outline,
                            'Barang ini sudah ditandai Terjual di tokomu.',
                            const Color(0xFFF3F4EF),
                        ),
                        const SizedBox(height: 12),
                    ],
                    if (d['bukti_path'] != null) _kartuBukti(d['bukti_path'] as String),
                    for (final w in aksi)
                        Padding(padding: const EdgeInsets.only(bottom: 8), child: w),
                    if (ulasan.isNotEmpty)
                        Card(
                            child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: ulasan,
                                ),
                            ),
                        ),
                ],
            ),
        );
    }
}
