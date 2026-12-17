import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../services/barang_service.dart';
import '../services/pesanan_service.dart';

class PesananDetailScreen extends StatefulWidget {
    const PesananDetailScreen({super.key, required this.id, required this.penjual});

    final int id;
    final bool penjual;

    @override
    State<PesananDetailScreen> createState() => _PesananDetailScreenState();
}

class _PesananDetailScreenState extends State<PesananDetailScreen> {
    Map<String, Object?>? _data;

    @override
    void initState() {
        super.initState();
        _muat();
    }

    Future<void> _muat() async {
        final data = await PesananService.detail(widget.id);
        if (mounted) setState(() => _data = data);
    }

    Future<void> _ubah(String judul, String dari, String ke) async {
        final yakin = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
                title: Text('$judul pesanan?'),
                actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Batal'),
                    ),
                    FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: Text(judul),
                    ),
                ],
            ),
        );
        if (yakin != true) return;

        await PesananService.ubahStatus(widget.id, dari, ke);
        _muat();
    }

    Future<void> _unggah(ImageSource sumber) async {
        final file = await ImagePicker().pickImage(
            source: sumber,
            maxWidth: 1024,
            imageQuality: 80,
        );
        if (file == null) return;

        final folder = await getApplicationDocumentsDirectory();
        final tujuan = p.join(folder.path, p.basename(file.path));
        await File(file.path).copy(tujuan);
        await PesananService.simpanBukti(widget.id, tujuan);
        _muat();
    }

    List<Widget> _aksi(String status, String? bukti) {
        if (widget.penjual && status == 'dipesan') {
            return [
                FilledButton(
                    onPressed: () => _ubah('Konfirmasi', 'dipesan', 'dikonfirmasi'),
                    child: const Text('Konfirmasi'),
                ),
                OutlinedButton(
                    onPressed: () => _ubah('Tolak', 'dipesan', 'ditolak'),
                    child: const Text('Tolak'),
                ),
            ];
        }
        if (widget.penjual && status == 'dikonfirmasi') {
            return [
                if (bukti == null) const Text('Menunggu bukti dari pembeli'),
                FilledButton(
                    onPressed: bukti == null
                        ? null
                        : () => _ubah('Selesaikan', 'dikonfirmasi', 'selesai'),
                    child: const Text('Selesaikan Pesanan'),
                ),
            ];
        }
        if (!widget.penjual && status == 'dikonfirmasi') {
            return [
                FilledButton.icon(
                    onPressed: () => _unggah(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Foto Bukti'),
                ),
                OutlinedButton.icon(
                    onPressed: () => _unggah(ImageSource.gallery),
                    icon: const Icon(Icons.photo),
                    label: const Text('Bukti dari Galeri'),
                ),
            ];
        }
        return [];
    }

    @override
    Widget build(BuildContext context) {
        final d = _data;
        return Scaffold(
            appBar: AppBar(title: const Text('Detail Pesanan')),
            body: d == null
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                        Text(
                            '${d['barang']}',
                            style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        Text('Status: ${d['status']}'.toUpperCase()),
                        const SizedBox(height: 16),
                        if (widget.penjual)
                            Text('Pembeli: ${d['pembeli']} (${d['no_wa']})'),
                        Text('Harga sepakat: ${rupiah(d['harga_sepakat'])}'),
                        Text('Lokasi COD: ${d['lokasi_cod']}'),
                        Text('Jadwal COD: ${d['jadwal_cod']}'),
                        Text('Tanggal pesan: ${d['tanggal']}'),
                        const SizedBox(height: 16),
                        if (d['bukti_path'] != null)
                            Image.file(File(d['bukti_path'] as String), height: 250),
                        const SizedBox(height: 16),
                        ..._aksi('${d['status']}', d['bukti_path'] as String?),
                    ],
                ),
        );
    }
}
