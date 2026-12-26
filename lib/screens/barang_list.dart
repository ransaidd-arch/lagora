import 'dart:io';

import 'package:flutter/material.dart';

import '../services/barang_service.dart';
import '../theme.dart';
import '../widgets/badge_barang.dart';
import '../widgets/kosong.dart';
import 'barang_detail_screen.dart';
import 'barang_form_screen.dart';

class BarangList extends StatefulWidget {
    const BarangList({super.key, required this.penjual, this.lokasi, this.onResetLokasi});

    final bool penjual;
    final String? lokasi;
    final VoidCallback? onResetLokasi;

    @override
    State<BarangList> createState() => _BarangListState();
}

class _BarangListState extends State<BarangList> {
    final _cariCtrl = TextEditingController();
    List<Map<String, Object?>>? _barang;
    List<Map<String, Object?>> _kategori = [];
    String _cari = '';
    int? _kategoriId;

    bool get _adaFilter => _cari.isNotEmpty || _kategoriId != null || widget.lokasi != null;

    @override
    void initState() {
        super.initState();
        _muat();
    }

    @override
    void didUpdateWidget(BarangList lama) {
        super.didUpdateWidget(lama);
        if (lama.lokasi != widget.lokasi) _muat();
    }

    @override
    void dispose() {
        _cariCtrl.dispose();
        super.dispose();
    }

    Future<void> _muat() async {
        final kategori = await BarangService.kategori();
        final barang = await BarangService.daftar(
            cari: _cari,
            kategoriId: _kategoriId,
            lokasi: widget.lokasi,
            hanyaTersedia: !widget.penjual,
        );
        if (!mounted) return;
        setState(() {
            _kategori = kategori;
            _barang = barang;
        });
    }

    void _reset() {
        _cariCtrl.clear();
        _cari = '';
        _kategoriId = null;
        widget.onResetLokasi?.call();
        _muat();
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

    Widget _foto(String? path) {
        return ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: path == null
                ? Container(
                width: 88,
                height: 88,
                color: const Color(0xFFEFF2EC),
                child: const Icon(Icons.image, color: teksRedup),
            )
                : Image.file(File(path), width: 88, height: 88, fit: BoxFit.cover),
        );
    }

    Widget _item(Map<String, Object?> b) {
        final foto = (b['foto_path'] as String?)?.split('|').first;
        final status = b['status_pesanan'] as String?;
        final terkunci = widget.penjual && status != null;
        return Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
                onTap: () => _buka(BarangDetailScreen(barang: b)),
                child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                        children: [
                            Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                    _foto(foto),
                                    const SizedBox(width: 12),
                                    Expanded(
                                        child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                                Row(
                                                    children: [
                                                        Expanded(
                                                            child: Text(
                                                                '${b['nama']}',
                                                                maxLines: 2,
                                                                overflow: TextOverflow.ellipsis,
                                                                style: const TextStyle(
                                                                    fontWeight: FontWeight.w600,
                                                                ),
                                                            ),
                                                        ),
                                                        if (widget.penjual) BadgeBarang(status: status),
                                                    ],
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                    rupiah(b['harga']),
                                                    style: const TextStyle(
                                                        fontSize: 17,
                                                        fontWeight: FontWeight.bold,
                                                    ),
                                                ),
                                                const SizedBox(height: 6),
                                                Row(
                                                    children: [
                                                        const Icon(
                                                            Icons.location_on,
                                                            size: 15,
                                                            color: hijauTua,
                                                        ),
                                                        const SizedBox(width: 2),
                                                        Expanded(
                                                            child: Text(
                                                                '${b['lokasi']} · ${b['kategori_nama']}',
                                                                maxLines: 1,
                                                                overflow: TextOverflow.ellipsis,
                                                                style: const TextStyle(
                                                                    fontSize: 13,
                                                                    color: teksRedup,
                                                                ),
                                                            ),
                                                        ),
                                                    ],
                                                ),
                                            ],
                                        ),
                                    ),
                                ],
                            ),
                            if (widget.penjual && !terkunci) ...[
                                const SizedBox(height: 12),
                                Row(
                                    children: [
                                        Expanded(
                                            child: OutlinedButton.icon(
                                                onPressed: () => _buka(BarangFormScreen(barang: b)),
                                                icon: const Icon(Icons.edit_outlined, size: 18),
                                                label: const Text('Edit'),
                                            ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                            child: OutlinedButton.icon(
                                                style: OutlinedButton.styleFrom(
                                                    backgroundColor: const Color(0xFFFBE9E7),
                                                    foregroundColor: const Color(0xFF9B2C2C),
                                                    side: BorderSide.none,
                                                ),
                                                onPressed: () => _hapus(b['id'] as int),
                                                icon: const Icon(Icons.delete_outline, size: 18),
                                                label: const Text('Hapus'),
                                            ),
                                        ),
                                    ],
                                ),
                            ],
                        ],
                    ),
                ),
            ),
        );
    }

    Widget _kartu(Map<String, Object?> b) {
        final foto = (b['foto_path'] as String?)?.split('|').first;
        return Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
                onTap: () => _buka(BarangDetailScreen(barang: b)),
                child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                            Expanded(
                                child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: SizedBox.expand(
                                        child: foto == null
                                            ? const ColoredBox(
                                            color: Color(0xFFEFF2EC),
                                            child: Icon(Icons.image, color: teksRedup),
                                        )
                                            : Image.file(File(foto), fit: BoxFit.cover),
                                    ),
                                ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                                '${b['nama']}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 2),
                            Text(
                                rupiah(b['harga']),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 6),
                            Row(
                                children: [
                                    const Icon(Icons.location_on_outlined, size: 14, color: teksRedup),
                                    Expanded(
                                        child: Text(
                                            '${b['lokasi']}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(fontSize: 12, color: teksRedup),
                                        ),
                                    ),
                                    const BadgeBarang(),
                                ],
                            ),
                        ],
                    ),
                ),
            ),
        );
    }

    Widget _isi() {
        final barang = _barang;
        if (barang == null) return const Center(child: CircularProgressIndicator());
        if (barang.isEmpty) {
            return _adaFilter
                ? Kosong(
                ikon: Icons.search_off,
                judul: 'Tidak ada barang yang cocok',
                teks: 'Coba ubah kata pencarian, pilih kategori lain, atau pilih lokasi lain di Solo Raya.',
                tombol: 'Reset filter',
                onTombol: _reset,
            )
                : Kosong(
                ikon: Icons.inventory_2_outlined,
                judul: 'Belum ada barang',
                teks: widget.penjual
                    ? 'Tambahkan barang pertamamu dengan tombol di bawah.'
                    : 'Barang yang dijual akan muncul di sini.',
            );
        }
        if (!widget.penjual) {
            return GridView.builder(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + MediaQuery.paddingOf(context).bottom),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    mainAxisExtent: 260,
                ),
                itemCount: barang.length,
                itemBuilder: (_, i) => _kartu(barang[i]),
            );
        }
        return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88) + EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
            children: barang.map(_item).toList(),
        );
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            floatingActionButton: widget.penjual
                ? Padding(
                padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
                child: FloatingActionButton.extended(
                    backgroundColor: hijauTua,
                    foregroundColor: Colors.white,
                    onPressed: () => _buka(const BarangFormScreen()),
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah Barang'),
                ),
            )
                : null,
            body: Column(
                children: [
                    Padding(
                        padding: const EdgeInsets.all(16),
                        child: TextField(
                            controller: _cariCtrl,
                            decoration: InputDecoration(
                                hintText: 'Cari barang',
                                prefixIcon: const Icon(Icons.search),
                                suffixIcon: _cari.isEmpty
                                    ? null
                                    : IconButton(
                                    icon: const Icon(Icons.close),
                                    onPressed: () {
                                        _cariCtrl.clear();
                                        _cari = '';
                                        _muat();
                                    },
                                ),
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
                    const SizedBox(height: 4),
                    Expanded(child: _isi()),
                ],
            ),
        );
    }
}