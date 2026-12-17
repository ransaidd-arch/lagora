import 'package:flutter/material.dart';

import '../services/barang_service.dart';
import '../services/pesanan_service.dart';
import 'pesanan_detail_screen.dart';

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

    @override
    Widget build(BuildContext context) {
        if (_data == null) return const Center(child: CircularProgressIndicator());
        if (_data!.isEmpty) return const Center(child: Text('Belum ada pesanan'));

        return ListView(
            padding: const EdgeInsets.all(16),
            children: [
                for (final p in _data!)
                    Card(
                        child: ListTile(
                            title: Text('${p['barang']}'),
                            subtitle: Text(
                                '${rupiah(p['harga_sepakat'])}\n${p['tanggal']}',
                            ),
                            isThreeLine: true,
                            trailing: Text('${p['status']}'.toUpperCase()),
                            onTap: () async {
                                await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => PesananDetailScreen(
                                            id: p['id'] as int,
                                            penjual: widget.penjual,
                                        ),
                                    ),
                                );
                                _muat();
                            },
                        ),
                    ),
            ],
        );
    }
}
