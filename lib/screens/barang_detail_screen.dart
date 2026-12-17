import 'dart:io';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/auth_service.dart';
import '../services/barang_service.dart';
import '../services/pesanan_service.dart';
import 'checkout_screen.dart';

class BarangDetailScreen extends StatefulWidget {
    const BarangDetailScreen({super.key, required this.barang});

    final Map<String, Object?> barang;

    @override
    State<BarangDetailScreen> createState() => _BarangDetailScreenState();
}

class _BarangDetailScreenState extends State<BarangDetailScreen> {
    bool _pembeli = false;
    bool _sudahNego = false;

    @override
    void initState() {
        super.initState();
        AuthService.currentUser().then((user) {
            if (mounted) setState(() => _pembeli = user?['role'] == 'pembeli');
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
        final foto = barang['foto_path'] as String?;
        return Scaffold(
            appBar: AppBar(title: const Text('Detail Barang')),
            body: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                    if (foto != null) Image.file(File(foto), height: 280),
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
                    const SizedBox(height: 24),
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
