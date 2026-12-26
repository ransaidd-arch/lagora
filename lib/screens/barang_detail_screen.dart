import 'dart:io';

import 'package:flutter/material.dart';

import '../widgets/avatar_user.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/auth_service.dart';
import '../services/barang_service.dart';
import '../services/pesanan_service.dart';
import '../services/ulasan_service.dart';
import '../theme.dart';
import '../widgets/badge_barang.dart';
import '../widgets/lihat_foto.dart';
import 'checkout_screen.dart';
import 'ulasan_list.dart';

class BarangDetailScreen extends StatefulWidget {
    const BarangDetailScreen({super.key, required this.barang});

    final Map<String, Object?> barang;

    @override
    State<BarangDetailScreen> createState() => _BarangDetailScreenState();
}

class _BarangDetailScreenState extends State<BarangDetailScreen> {
    bool _pembeli = false;
    bool _sudahNego = false;
    int _halaman = 0;
    Map<String, Object?>? _penjual;

    @override
    void initState() {
        super.initState();
        AuthService.currentUser().then((user) {
            if (mounted) setState(() => _pembeli = user?['role'] == 'pembeli');
        });
        UlasanService.info(widget.barang['penjual_id'] as int).then((info) {
            if (mounted) setState(() => _penjual = info);
        });
    }

    Future<void> _nego() async {
        final nomor = await PesananService.waPenjual(
            widget.barang['penjual_id'] as int,
        );
        final link = Uri.https('wa.me', '/$nomor', {
            'text': 'Halo, saya mau nego ${widget.barang['nama']}',
        });
        setState(() => _sudahNego = true);

        final terbuka = await launchUrl(link, mode: LaunchMode.externalApplication);
        if (!terbuka && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('WhatsApp tidak bisa dibuka')),
            );
        }
    }

    Widget _kartu(String judul, Widget isi) {
        return Card(
            child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                        Text(
                            judul,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        isi,
                    ],
                ),
            ),
        );
    }

    Widget _galeri(List<String> foto) {
        return Card(
            clipBehavior: Clip.antiAlias,
            child: SizedBox(
                height: 260,
                child: foto.isEmpty
                    ? const Center(child: Icon(Icons.image, size: 48, color: teksRedup))
                    : Stack(
                    children: [
                        PageView(
                            onPageChanged: (i) => setState(() => _halaman = i),
                            children: [
                                for (final f in foto)
                                    GestureDetector(
                                        onTap: () => Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                                builder: (_) =>
                                                    LihatFoto(foto: foto, awal: foto.indexOf(f)),
                                            ),
                                        ),
                                        child: Image.file(
                                            File(f),
                                            fit: BoxFit.cover,
                                            width: double.infinity,
                                            height: double.infinity,
                                        ),
                                    ),
                            ],
                        ),
                        if (foto.length > 1)
                            Positioned(
                                right: 12,
                                bottom: 12,
                                child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                        color: Colors.black54,
                                        borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                        '${_halaman + 1}/${foto.length}',
                                        style: const TextStyle(color: Colors.white, fontSize: 12),
                                    ),
                                ),
                            ),
                    ],
                ),
            ),
        );
    }

    Widget _kartuPenjual(double? rata) {
        final p = _penjual;
        if (p == null) return const SizedBox.shrink();
        return Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => UlasanPenjualScreen(
                            penjualId: widget.barang['penjual_id'] as int,
                        ),
                    ),
                ),
                child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                            const Text(
                                'Informasi penjual',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            Row(
                                children: [
                                    AvatarUser(
                                        userId: widget.barang['penjual_id'] as int,
                                        nama: '${p['nama']}',
                                        radius: 22,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                        child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                                Text(
                                                    '${p['nama']}',
                                                    style: const TextStyle(fontWeight: FontWeight.w600),
                                                ),
                                                const Text(
                                                    'Penjual lokal · COD Solo Raya',
                                                    style: TextStyle(fontSize: 13, color: teksRedup),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                    rata == null
                                                        ? 'Belum ada ulasan'
                                                        : '★ ${rata.toStringAsFixed(1)} (${p['jumlah']} ulasan)',
                                                    style: const TextStyle(fontSize: 13),
                                                ),
                                            ],
                                        ),
                                    ),
                                    const Icon(Icons.chevron_right, color: teksRedup),
                                ],
                            ),
                        ],
                    ),
                ),
            ),
        );
    }

    Widget _barisAksi() {
        return Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: garis)),
            ),
            child: SafeArea(
                top: false,
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                        if (!_sudahNego)
                            const Padding(
                                padding: EdgeInsets.only(bottom: 8),
                                child: Text(
                                    'Nego dulu lewat WhatsApp untuk membuka Checkout.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 13, color: teksRedup),
                                ),
                            ),
                        FilledButton(
                            onPressed: _sudahNego
                                ? () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => CheckoutScreen(barang: widget.barang),
                                ),
                            )
                                : null,
                            child: const Text('Checkout'),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                            onPressed: _nego,
                            icon: const Icon(Icons.chat_outlined, size: 18),
                            label: const Text('Nego via WhatsApp'),
                        ),
                    ],
                ),
            ),
        );
    }

    @override
    Widget build(BuildContext context) {
        final barang = widget.barang;
        final foto = (barang['foto_path'] as String?)?.split('|') ?? <String>[];
        final rata = (_penjual?['rata'] as num?)?.toDouble();
        return Scaffold(
            appBar: AppBar(
                titleSpacing: 0,
                title: const Text(
                    'Kembali',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
            ),
            body: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                    _galeri(foto),
                    const SizedBox(height: 8),
                    Align(
                        alignment: Alignment.centerLeft,
                        child: BadgeBarang(status: barang['status_pesanan'] as String?),
                    ),
                    const SizedBox(height: 8),
                    Text(
                        '${barang['nama']}',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    Text(
                        rupiah(barang['harga']),
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Row(
                        children: [
                            Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(color: garis),
                                ),
                                child: Text(
                                    '${barang['kategori_nama']}',
                                    style: const TextStyle(fontSize: 12),
                                ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.location_on, size: 16, color: hijauTua),
                            Text(
                                ' ${barang['lokasi']}',
                                style: const TextStyle(fontSize: 13, color: teksRedup),
                            ),
                        ],
                    ),
                    const SizedBox(height: 16),
                    _kartu('Kondisi barang', Text('${barang['kondisi']}')),
                    _kartu('Deskripsi', Text('${barang['deskripsi']}')),
                    _kartuPenjual(rata),
                ],
            ),
            bottomNavigationBar: _pembeli ? _barisAksi() : null,
        );
    }
}