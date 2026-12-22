import 'dart:io';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/auth_service.dart';
import '../services/barang_service.dart';
import '../services/pesanan_service.dart';
import '../services/ulasan_service.dart';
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

    @override
    Widget build(BuildContext context) {
        final barang = widget.barang;
        final foto = (barang['foto_path'] as String?)?.split('|') ?? <String>[];
        final rata = (_penjual?['rata'] as num?)?.toDouble();
        return Scaffold(
            appBar: AppBar(title: const Text('Detail Barang')),
            body: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                    if (foto.isNotEmpty)
                        SizedBox(
                            height: 280,
                            child: PageView(
                                onPageChanged: (i) => setState(() => _halaman = i),
                                children: [
                                    for (final f in foto)
                                        Image.file(File(f), fit: BoxFit.contain),
                                ],
                            ),
                        ),
                    if (foto.length > 1)
                        Center(child: Text('${_halaman + 1}/${foto.length}')),
                    const SizedBox(height: 16),
                    Text(
                        '${barang['nama']}',
                        style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    Text(
                        rupiah(barang['harga']),
                        style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    Text('Kondisi: ${barang['kondisi']}'),
                    const SizedBox(height: 8),
                    Text('${barang['deskripsi']}'),
                    const SizedBox(height: 16),
                    if (_penjual != null)
                        Card(
                            child: ListTile(
                                leading: const Icon(Icons.storefront),
                                title: Text('${_penjual!['nama']}'),
                                subtitle: Text(
                                    rata == null
                                        ? 'Belum ada ulasan'
                                        : '★ ${rata.toStringAsFixed(1)} (${_penjual!['jumlah']} ulasan)',
                                ),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => UlasanPenjualScreen(
                                            penjualId: barang['penjual_id'] as int,
                                        ),
                                    ),
                                ),
                            ),
                        ),
                    const SizedBox(height: 8),
                    if (_pembeli) ...[
                        OutlinedButton.icon(
                            onPressed: _nego,
                            icon: const Icon(Icons.chat),
                            label: const Text('Nego via WhatsApp'),
                        ),
                        FilledButton(
                            onPressed: _sudahNego
                                ? () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => CheckoutScreen(barang: barang),
                                ),
                            )
                                : null,
                            child: const Text('Checkout'),
                        ),
                    ],
                ],
            ),
        );
    }
}