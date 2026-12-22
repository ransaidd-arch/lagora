import 'package:flutter/material.dart';

import '../services/ringkasan_service.dart';
import '../services/ulasan_service.dart';

class DashboardScreen extends StatefulWidget {
    const DashboardScreen({super.key, required this.userId});

    final int userId;

    @override
    State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
    Map<String, int>? _hitung;
    Map<String, Object?>? _info;

    @override
    void initState() {
        super.initState();
        _muat();
    }

    Future<void> _muat() async {
        final hitung = await RingkasanService.hitung(widget.userId);
        final info = await UlasanService.info(widget.userId);
        if (mounted) {
            setState(() {
                _hitung = hitung;
                _info = info;
            });
        }
    }

    Widget _kotak(String label, String nilai) {
        return Card(
            child: Center(
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                        Text(
                            nilai,
                            style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        Text(label),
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
        final totalPesanan =
            h['dipesan']! + h['dikonfirmasi']! + h['selesai']! + h['ditolak']!;
        return ListView(
            padding: const EdgeInsets.all(16),
            children: [
                Text(
                    'Halo, ${info['nama']}',
                    style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1.4,
                    children: [
                        _kotak('Total barang', '${h['barang']}'),
                        _kotak('Total pesanan', '$totalPesanan'),
                        _kotak('Dipesan', '${h['dipesan']}'),
                        _kotak('Dikonfirmasi', '${h['dikonfirmasi']}'),
                        _kotak('Selesai', '${h['selesai']}'),
                        _kotak('Ditolak', '${h['ditolak']}'),
                        _kotak('Total ulasan', '${info['jumlah']}'),
                        _kotak('Rata-rata rating', rata == null ? '-' : rata.toStringAsFixed(1)),
                    ],
                ),
            ],
        );
    }
}
