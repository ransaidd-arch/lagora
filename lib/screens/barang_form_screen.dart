import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../services/barang_service.dart';

class BarangFormScreen extends StatefulWidget {
    const BarangFormScreen({super.key, this.barang});

    final Map<String, Object?>? barang;

    @override
    State<BarangFormScreen> createState() => _BarangFormScreenState();
}

class _BarangFormScreenState extends State<BarangFormScreen> {
    final _form = GlobalKey<FormState>();
    late final _nama = _isi('nama');
    late final _harga = _isi('harga');
    late final _kondisi = _isi('kondisi');
    late final _deskripsi = _isi('deskripsi');
    late String? _foto = widget.barang?['foto_path'] as String?;
    late int? _kategoriId = widget.barang?['kategori_id'] as int?;
    List<Map<String, Object?>>? _kategori;

    TextEditingController _isi(String kolom) =>
        TextEditingController(text: '${widget.barang?[kolom] ?? ''}');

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
        final file = await ImagePicker().pickImage(
            source: sumber,
            maxWidth: 1024,
            imageQuality: 80,
        );
        if (file == null) return;

        final folder = await getApplicationDocumentsDirectory();
        final tujuan = p.join(folder.path, p.basename(file.path));
        await File(file.path).copy(tujuan);
        if (mounted) setState(() => _foto = tujuan);
    }

    Future<void> _simpan() async {
        if (!_form.currentState!.validate()) return;
        if (_foto == null) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Foto barang wajib diisi')),
            );
            return;
        }

        await BarangService.simpan({
            'kategori_id': _kategoriId,
            'nama': _nama.text.trim(),
            'harga': int.parse(_harga.text.trim()),
            'kondisi': _kondisi.text.trim(),
            'deskripsi': _deskripsi.text.trim(),
            'foto_path': _foto,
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
            child: TextFormField(
                controller: controller,
                maxLines: baris,
                keyboardType: angka ? TextInputType.number : null,
                decoration: InputDecoration(labelText: label),
                validator: (v) {
                    if (v!.trim().isEmpty) return '$label wajib diisi';
                    if (angka && (int.tryParse(v.trim()) ?? 0) <= 0) {
                        return 'Isi angka saja, lebih dari 0';
                    }
                    return null;
                },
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
                                if (_foto != null)
                                    Image.file(File(_foto!), height: 200),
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
