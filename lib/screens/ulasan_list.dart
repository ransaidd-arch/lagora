import 'package:flutter/material.dart';

import '../widgets/avatar_user.dart';

import '../theme.dart';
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
            padding: const EdgeInsets.all(16) + EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
            children: [
                for (final u in _data!)
                    KartuUlasan(
                        ulasan: u,
                        onBalas: widget.bisaBalas ? () => _balas(u) : null,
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

class KartuUlasan extends StatelessWidget {
    const KartuUlasan({super.key, required this.ulasan, this.onBalas});

    final Map<String, Object?> ulasan;
    final VoidCallback? onBalas;

    @override
    Widget build(BuildContext context) {
        final u = ulasan;
        final rating = u['rating'] as int;
        return Card(
            child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                        Row(
                            children: [
                                AvatarUser(userId: u['pembeli_id'] as int, nama: '${u['pembeli']}'),
                                const SizedBox(width: 12),
                                Expanded(
                                    child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                            Text('${u['pembeli']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                            const SizedBox(height: 2),
                                            Row(
                                                children: [
                                                    for (var i = 1; i <= 5; i++)
                                                        Icon(
                                                            i <= rating ? Icons.star_rounded : Icons.star_outline_rounded,
                                                            size: 18,
                                                            color: const Color(0xFFF4B400),
                                                        ),
                                                ],
                                            ),
                                        ],
                                    ),
                                ),
                            ],
                        ),
                        const SizedBox(height: 12),
                        Text('${u['komentar']}', style: const TextStyle(fontSize: 15, height: 1.4)),
                        const SizedBox(height: 10),
                        Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(color: krem, borderRadius: BorderRadius.circular(999)),
                            child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                    const Icon(Icons.inventory_2_outlined, size: 14, color: teksRedup),
                                    const SizedBox(width: 6),
                                    Flexible(
                                        child: Text(
                                            '${u['barang']}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(fontSize: 12, color: teksRedup),
                                        ),
                                    ),
                                ],
                            ),
                        ),
                        if (u['balasan'] != null)
                            Container(
                                width: double.infinity,
                                margin: const EdgeInsets.only(top: 12),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                    color: hijauMuda.withValues(alpha: 0.3),
                                    borderRadius: BorderRadius.circular(14),
                                ),
                                child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                        const Row(
                                            children: [
                                                Icon(Icons.storefront, size: 16, color: hijauTua),
                                                SizedBox(width: 6),
                                                Text(
                                                    'Balasan penjual',
                                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: hijauTua),
                                                ),
                                            ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text('${u['balasan']}'),
                                    ],
                                ),
                            ),
                        if (onBalas != null)
                            Align(
                                alignment: Alignment.centerRight,
                                child: Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: TextButton.icon(
                                        style: TextButton.styleFrom(
                                            backgroundColor: hijauTua,
                                            foregroundColor: Colors.white,
                                        ),
                                        onPressed: onBalas,
                                        icon: const Icon(Icons.reply_rounded, size: 18),
                                        label: Text(u['balasan'] == null ? 'Balas' : 'Ubah balasan'),
                                    ),
                                ),
                            ),
                    ],
                ),
            ),
        );
    }
}