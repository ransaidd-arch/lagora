import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../services/barang_service.dart';
import '../services/pesanan_service.dart';
import '../services/ulasan_service.dart';
import 'ulasan_form_screen.dart';
import 'ulasan_list.dart';

class PesananDetailScreen extends StatefulWidget {
    const PesananDetailScreen({super.key, required this.id, required this.penjual});

    final int id;
    final bool penjual;

    @override
    State<PesananDetailScreen> createState() => _PesananDetailScreenState();
}

class _PesananDetailScreenState extends State<PesananDetailScreen> {
    Map<String, Object?>? _data;
    Map<String, Object?>? _ulasan;
    String? _buktiBaru;

    @override
    void initState() {
        super.initState();
        _muat();
    }

    Future<void> _muat() async {
        final data = await PesananService.detail(widget.id);
        final ulasan = await UlasanService.dariPesanan(widget.id);
        if (mounted) {
            setState(() {
                _data = data;
                _ulasan = ulasan;
            });
        }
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
        if (mounted) setState(() => _buktiBaru = tujuan);
    }

    Future<void> _kirimBukti() async {
        await PesananService.simpanBukti(widget.id, _buktiBaru!);
        if (!mounted) return;
        setState(() => _buktiBaru = null);
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Bukti berhasil dikirim')),
        );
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
            if (_buktiBaru != null) {
                return [
                    const Text('Pratinjau bukti baru'),
                    Image.file(File(_buktiBaru!), height: 250),
                    FilledButton(
                        onPressed: _kirimBukti,
                        child: const Text('Kirim Bukti'),
                    ),
                    OutlinedButton(
                        onPressed: () => setState(() => _buktiBaru = null),
                        child: const Text('Batal'),
                    ),
                ];
            }
            return [
                if (bukti != null) const Text('Bukti sudah terkirim, menunggu penjual'),
                FilledButton.icon(
                    onPressed: () => _unggah(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: Text(bukti == null ? 'Foto Bukti' : 'Ganti dengan Kamera'),
                ),
                OutlinedButton.icon(
                    onPressed: () => _unggah(ImageSource.gallery),
                    icon: const Icon(Icons.photo),
                    label: Text(bukti == null ? 'Bukti dari Galeri' : 'Ganti dari Galeri'),
                ),
            ];
        }
        return [];
    }

    Future<void> _editUlasan(Map<String, Object?> ulasan) async {
        await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => UlasanFormScreen(ulasan: ulasan)),
        );
        _muat();
    }

    Future<void> _hapusUlasan(int id) async {
        final yakin = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
                title: const Text('Hapus ulasan?'),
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

        await UlasanService.hapus(id);
        _muat();
    }

    List<Widget> _bagianUlasan(String status) {
        final u = _ulasan;
        if (u != null) {
            return [
                const Divider(),
                const Text('Ulasan untuk penjual'),
                Text(bintang(u['rating'] as int)),
                Text('${u['komentar']}'),
                if (u['balasan'] != null) Text('Balasan penjual: ${u['balasan']}'),
                if (!widget.penjual && u['balasan'] != null)
                    const Text('Ulasan terkunci karena sudah dibalas penjual'),
                if (!widget.penjual && u['balasan'] == null)
                    Row(
                        children: [
                            TextButton(
                                onPressed: () => _editUlasan(u),
                                child: const Text('Edit ulasan'),
                            ),
                            TextButton(
                                onPressed: () => _hapusUlasan(u['id'] as int),
                                child: const Text('Hapus ulasan'),
                            ),
                        ],
                    ),
            ];
        }
        if (!widget.penjual && status == 'selesai') {
            return [
                FilledButton(
                    onPressed: () async {
                        await Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => UlasanFormScreen(pesananId: widget.id),
                            ),
                        );
                        _muat();
                    },
                    child: const Text('Nilai Penjual'),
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
                    ..._bagianUlasan('${d['status']}'),
                ],
            ),
        );
    }
}