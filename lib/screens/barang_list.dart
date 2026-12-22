import 'dart:io';

import 'package:flutter/material.dart';

import '../services/barang_service.dart';
import 'barang_detail_screen.dart';
import 'barang_form_screen.dart';

class BarangList extends StatefulWidget {
    const BarangList({super.key, required this.penjual});

    final bool penjual;

    @override
    State<BarangList> createState() => _BarangListState();
}

class _BarangListState extends State<BarangList> {
    List<Map<String, Object?>> _barang = [];
    List<Map<String, Object?>> _kategori = [];
    String _cari = '';
    int? _kategoriId;

    @override
    void initState() {
        super.initState();
        _muat();
    }

    Future<void> _muat() async {
        final kategori = await BarangService.kategori();
        final barang = await BarangService.daftar(
            cari: _cari,
            kategoriId: _kategoriId,
            hanyaTersedia: !widget.penjual,
        );
        if (!mounted) return;
        setState(() {
            _kategori = kategori;
            _barang = barang;
        });
    }

    Future<void> _buka(Widget layar) async {
        await Navigator.push(context, MaterialPageRoute(builder: (_) => layar));
        _muat();
    }

    Future<void> _hapus(int id) async {
        final yakin = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
                title: const Text('Hapus barang?'),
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

        final berhasil = await BarangService.hapus(id);
        if (!mounted) return;
        if (!berhasil) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Barang sudah pernah dipesan')),
            );
        }
        _muat();
    }

    Widget _chip(String nama, int? id) {
        return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
                label: Text(nama),
                selected: _kategoriId == id,
                onSelected: (_) {
                    _kategoriId = id;
                    _muat();
                },
            ),
        );
    }

    Widget _item(Map<String, Object?> b) {
        final foto = (b['foto_path'] as String?)?.split('|').first;
        final status = b['status_pesanan'] as String?;
        final terkunci = widget.penjual && status != null;
        return Card(
            child: ListTile(
                leading: foto == null
                    ? const Icon(Icons.image)
                    : Image.file(File(foto), width: 56, height: 56, fit: BoxFit.cover),
                title: Text('${b['nama']}'),
                subtitle: Text(
                    status == null
                        ? rupiah(b['harga'])
                        : '${rupiah(b['harga'])} • ${status == 'selesai' ? 'Terjual' : status}',
                ),
                onTap: () => _buka(BarangDetailScreen(barang: b)),
                trailing: widget.penjual && !terkunci
                    ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                        IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () => _buka(BarangFormScreen(barang: b)),
                        ),
                        IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () => _hapus(b['id'] as int),
                        ),
                    ],
                )
                    : null,
            ),
        );
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            floatingActionButton: widget.penjual
                ? FloatingActionButton.extended(
                onPressed: () => _buka(const BarangFormScreen()),
                icon: const Icon(Icons.add),
                label: const Text('Tambah Barang'),
            )
                : null,
            body: Column(
                children: [
                    Padding(
                        padding: const EdgeInsets.all(16),
                        child: TextField(
                            decoration: const InputDecoration(
                                hintText: 'Cari barang',
                                prefixIcon: Icon(Icons.search),
                            ),
                            onChanged: (v) {
                                _cari = v.trim();
                                _muat();
                            },
                        ),
                    ),
                    SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                            children: [
                                _chip('Semua', null),
                                for (final k in _kategori)
                                    _chip('${k['nama']}', k['id'] as int),
                            ],
                        ),
                    ),
                    Expanded(
                        child: _barang.isEmpty
                            ? const Center(child: Text('Barang tidak ditemukan'))
                            : ListView(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                            children: _barang.map(_item).toList(),
                        ),
                    ),
                ],
            ),
        );
    }
}