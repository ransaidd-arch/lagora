import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../services/barang_service.dart';
import '../widgets/field_berlabel.dart';

const _maksFoto = 5;

class BarangFormScreen extends StatefulWidget {
    const BarangFormScreen({super.key, this.barang});

    final Map<String, Object?>? barang;

    @override
    State<BarangFormScreen> createState() => _BarangFormScreenState();
}

class _BarangFormScreenState extends State<BarangFormScreen> {
    final _form = GlobalKey<FormState>();
    late final _nama = _isi('nama');
    late final _harga = TextEditingController(text: beriTitik('${widget.barang?['harga'] ?? ''}'));
    late final _kondisi = _isi('kondisi');
    late final _deskripsi = _isi('deskripsi');
    late final List<String> _foto = _fotoAwal();
    late int? _kategoriId = widget.barang?['kategori_id'] as int?;
    late String? _lokasi = widget.barang?['lokasi'] as String?;
    List<Map<String, Object?>>? _kategori;

    TextEditingController _isi(String kolom) =>
        TextEditingController(text: '${widget.barang?[kolom] ?? ''}');

    List<String> _fotoAwal() {
        final teks = widget.barang?['foto_path'] as String?;
        return teks == null || teks.isEmpty ? [] : teks.split('|');
    }

    @override
    void initState() {
        super.initState();
        BarangService.kategori().then((data) {
            if (mounted) setState(() => _kategori = data);
        });
    }

    @override
    void dispose() {
        _nama.dispose();
        _harga.dispose();
        _kondisi.dispose();
        _deskripsi.dispose();
        super.dispose();
    }

    Future<void> _ambilFoto(ImageSource sumber) async {
        final picker = ImagePicker();
        final List<XFile> dipilih;
        if (sumber == ImageSource.camera) {
            final file = await picker.pickImage(
                source: sumber,
                maxWidth: 1024,
                imageQuality: 80,
            );
            dipilih = file == null ? [] : [file];
        } else {
            dipilih = await picker.pickMultiImage(maxWidth: 1024, imageQuality: 80);
        }

        final folder = await getApplicationDocumentsDirectory();
        for (final file in dipilih) {
            if (_foto.length >= _maksFoto) break;
            final tujuan = p.join(folder.path, p.basename(file.path));
            await File(file.path).copy(tujuan);
            _foto.add(tujuan);
        }
        if (mounted) setState(() {});
    }

    Future<void> _simpan() async {
        if (!_form.currentState!.validate()) return;
        if (_foto.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Minimal 1 foto barang')),
            );
            return;
        }

        await BarangService.simpan({
            'kategori_id': _kategoriId,
            'lokasi': _lokasi,
            'nama': _nama.text.trim(),
            'harga': int.parse(_harga.text.replaceAll('.', '')),
            'kondisi': _kondisi.text.trim(),
            'deskripsi': _deskripsi.text.trim(),
            'foto_path': _foto.join('|'),
        }, widget.barang?['id'] as int?);
        if (mounted) Navigator.pop(context);
    }

    Widget _input(
        TextEditingController controller,
        String label, {
            bool angka = false,
            int baris = 1,
        }) {
        return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: FieldBerlabel(
                label: label,
                controller: controller,
                hint: 'Masukkan ${label.toLowerCase()}',
                baris: baris,
                keyboard: angka ? TextInputType.number : null,
                format: angka ? [FormatRibuan()] : null,
                validator: (v) {
                    if (v.isEmpty) return '$label wajib diisi';
                    if (angka && (int.tryParse(v.replaceAll('.', '')) ?? 0) <= 0) {
                        return 'Isi angka saja, lebih dari 0';
                    }
                    return null;
                },
            ),
        );
    }

    Widget _daftarFoto() {
        return SizedBox(
            height: 120,
            child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                    for (var i = 0; i < _foto.length; i++)
                        Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Stack(
                                children: [
                                    ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Image.file(File(_foto[i]), height: 120, width: 120, fit: BoxFit.cover),
                                    ),
                                    Positioned(
                                        right: 0,
                                        top: 0,
                                        child: IconButton.filled(
                                            iconSize: 16,
                                            onPressed: () => setState(() => _foto.removeAt(i)),
                                            icon: const Icon(Icons.close),
                                        ),
                                    ),
                                ],
                            ),
                        ),
                ],
            ),
        );
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(
                title: Text(widget.barang == null ? 'Tambah Barang' : 'Edit Barang'),
            ),
            body: _kategori == null
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                    key: _form,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                            if (_foto.isNotEmpty) _daftarFoto(),
                            Text(
                                '${_foto.length}/$_maksFoto foto',
                                textAlign: TextAlign.center,
                            ),
                            Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                    TextButton.icon(
                                        onPressed: () => _ambilFoto(ImageSource.camera),
                                        icon: const Icon(Icons.camera_alt),
                                        label: const Text('Kamera'),
                                    ),
                                    TextButton.icon(
                                        onPressed: () => _ambilFoto(ImageSource.gallery),
                                        icon: const Icon(Icons.photo),
                                        label: const Text('Galeri'),
                                    ),
                                ],
                            ),
                            _input(_nama, 'Nama barang'),
                            Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: DropdownButtonFormField<int>(
                                    initialValue: _kategoriId,
                                    decoration: const InputDecoration(
                                        labelText: 'Kategori',
                                    ),
                                    items: [
                                        for (final k in _kategori!)
                                            DropdownMenuItem(
                                                value: k['id'] as int,
                                                child: Text('${k['nama']}'),
                                            ),
                                    ],
                                    onChanged: (v) => _kategoriId = v,
                                    validator: (v) =>
                                    v == null ? 'Pilih kategori' : null,
                                ),
                            ),
                            Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: DropdownButtonFormField<String>(
                                    initialValue: _lokasi,
                                    decoration: const InputDecoration(
                                        labelText: 'Lokasi barang',
                                    ),
                                    items: [
                                        for (final l in daftarLokasi)
                                            DropdownMenuItem(value: l, child: Text(l)),
                                    ],
                                    onChanged: (v) => _lokasi = v,
                                    validator: (v) =>
                                    v == null ? 'Pilih lokasi' : null,
                                ),
                            ),
                            _input(_harga, 'Harga', angka: true),
                            _input(_kondisi, 'Kondisi'),
                            _input(_deskripsi, 'Deskripsi', baris: 3),
                            FilledButton(
                                onPressed: _simpan,
                                child: const Text('Simpan'),
                            ),
                        ],
                    ),
                ),
            ),
        );
    }
}