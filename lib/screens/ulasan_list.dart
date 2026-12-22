import 'package:flutter/material.dart';

import '../services/ulasan_service.dart';

String bintang(int rating) => '★' * rating + '☆' * (5 - rating);

class UlasanList extends StatefulWidget {
    const UlasanList({super.key, required this.penjualId, required this.bisaBalas});

    final int penjualId;
    final bool bisaBalas;

    @override
    State<UlasanList> createState() => _UlasanListState();
}

class _UlasanListState extends State<UlasanList> {
    List<Map<String, Object?>>? _data;

    @override
    void initState() {
        super.initState();
        _muat();
    }

    Future<void> _muat() async {
        final data = await UlasanService.untukPenjual(widget.penjualId);
        if (mounted) setState(() => _data = data);
    }

    Future<void> _balas(Map<String, Object?> ulasan) async {
        final controller = TextEditingController(text: '${ulasan['balasan'] ?? ''}');
        final teks = await showDialog<String>(
            context: context,
            builder: (context) => AlertDialog(
                title: const Text('Balas ulasan'),
                content: TextField(
                    controller: controller,
                    maxLines: 3,
                    decoration: const InputDecoration(hintText: 'Tulis balasan'),
                ),
                actions: [
                    if (ulasan['balasan'] != null)
                        TextButton(
                            onPressed: () => Navigator.pop(context, ''),
                            child: const Text('Hapus'),
                        ),
                    TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Batal'),
                    ),
                    FilledButton(
                        onPressed: () {
                            final isi = controller.text.trim();
                            Navigator.pop(context, isi.isEmpty ? null : isi);
                        },
                        child: const Text('Kirim'),
                    ),
                ],
            ),
        );
        if (teks == null) return;

        final id = ulasan['id'] as int;
        if (teks.isEmpty) {
            await UlasanService.hapusBalasan(id);
        } else {
            await UlasanService.balas(id, teks);
        }
        _muat();
    }

    @override
    Widget build(BuildContext context) {
        if (_data == null) return const Center(child: CircularProgressIndicator());
        if (_data!.isEmpty) return const Center(child: Text('Belum ada ulasan'));

        return ListView(
            padding: const EdgeInsets.all(16),
            children: [
                for (final u in _data!)
                    Card(
                        child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                    Text(bintang(u['rating'] as int)),
                                    Text('${u['komentar']}'),
                                    Text('${u['pembeli']} • ${u['barang']}'),
                                    if (u['balasan'] != null) ...[
                                        const SizedBox(height: 8),
                                        Text('Balasan penjual: ${u['balasan']}'),
                                    ],
                                    if (widget.bisaBalas)
                                        TextButton(
                                            onPressed: () => _balas(u),
                                            child: Text(
                                                u['balasan'] == null ? 'Balas' : 'Ubah balasan',
                                            ),
                                        ),
                                ],
                            ),
                        ),
                    ),
            ],
        );
    }
}

class UlasanPenjualScreen extends StatelessWidget {
    const UlasanPenjualScreen({super.key, required this.penjualId});

    final int penjualId;

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(title: const Text('Ulasan Penjual')),
            body: UlasanList(penjualId: penjualId, bisaBalas: false),
        );
    }
}