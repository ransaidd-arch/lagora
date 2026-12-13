import 'dart:io';

import 'package:flutter/material.dart';

import '../services/barang_service.dart';

class BarangDetailScreen extends StatelessWidget {
  const BarangDetailScreen({super.key, required this.barang});

  final Map<String, Object?> barang;

  @override
  Widget build(BuildContext context) {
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
        ],
      ),
    );
  }
}