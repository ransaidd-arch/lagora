import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../services/barang_service.dart';
import '../theme.dart';
import '../widgets/field_berlabel.dart';
import '../widgets/gambar_barang.dart';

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
    List<String> _lokasiPilihan = daftarLokasi;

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
        muatDaftarLokasi().then((data) {
            if (!mounted) return;
            final pilihan = {...data, ?_lokasi}.toList()..sort();
            setState(() => _lokasiPilihan = pilihan);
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

    Future<void> _pilihLokasi(FormFieldState<String> field) async {
        final hasil = await showModalBottomSheet<String>(
            context: context,
            isScrollControlled: true,
            builder: (_) => _CariLokasiSheet(daftar: _lokasiPilihan, lokasi: _lokasi),
        );
        if (hasil == null || !mounted) return;
        setState(() => _lokasi = hasil);
        field.didChange(hasil);
    }

    Future<void> _simpan() async {
        if (!_form.currentState!.validate()) return;
        if (_foto.length < 2) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Minimal 2 foto barang')),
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
                                        child: SizedBox(
                                            width: 120,
                                            height: 120,
                                            child: gambarBarang(_foto[i]),
                                        ),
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
                                '${_foto.length}/$_maksFoto foto (minimal 2)',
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
                                child: FormField<String>(
                                    initialValue: _lokasi,
                                    validator: (v) => v == null ? 'Pilih lokasi' : null,
                                    builder: (field) => InkWell(
                                        onTap: () => _pilihLokasi(field),
                                        borderRadius: BorderRadius.circular(12),
                                        child: InputDecorator(
                                            decoration: InputDecoration(
                                                labelText: 'Lokasi barang',
                                                errorText: field.errorText,
                                                suffixIcon: const Icon(Icons.search),
                                            ),
                                            child: Text(
                                                field.value ?? 'Cari kota atau kabupaten',
                                                style: TextStyle(
                                                    color: field.value == null ? teksRedup : teksUtama,
                                                ),
                                            ),
                                        ),
                                    ),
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

class _CariLokasiSheet extends StatefulWidget {
    const _CariLokasiSheet({required this.daftar, required this.lokasi});
    final List<String> daftar;
    final String? lokasi;

    @override
    State<_CariLokasiSheet> createState() => _CariLokasiSheetState();
}

class _CariLokasiSheetState extends State<_CariLokasiSheet> {
    final _cari = TextEditingController();

    @override
    void dispose() {
        _cari.dispose();
        super.dispose();
    }

    @override
    Widget build(BuildContext context) {
        final kata = _cari.text.trim().toLowerCase();
        final hasil = widget.daftar
            .where((lokasi) => lokasi.toLowerCase().contains(kata))
            .toList();
        return SafeArea(
            child: Padding(
                padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
                child: SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.78,
                    child: Column(children: [
                        Padding(
                            padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
                            child: TextField(
                                controller: _cari,
                                autofocus: true,
                                decoration: InputDecoration(
                                    labelText: 'Cari kota atau kabupaten',
                                    prefixIcon: const Icon(Icons.search),
                                    suffixIcon: _cari.text.isEmpty
                                        ? null
                                        : IconButton(
                                            onPressed: () { _cari.clear(); setState(() {}); },
                                            icon: const Icon(Icons.close),
                                        ),
                                ),
                                onChanged: (_) => setState(() {}),
                            ),
                        ),
                        Expanded(
                            child: hasil.isEmpty
                                ? const Center(child: Text('Lokasi tidak ditemukan'))
                                : ListView.builder(
                                    itemCount: hasil.length,
                                    itemBuilder: (context, index) {
                                        final lokasi = hasil[index];
                                        return ListTile(
                                            leading: const Icon(Icons.location_on_outlined),
                                            title: Text(lokasi),
                                            trailing: widget.lokasi == lokasi
                                                ? const Icon(Icons.check, color: hijauTua)
                                                : null,
                                            onTap: () => Navigator.pop(context, lokasi),
                                        );
                                    },
                                ),
                        ),
                    ]),
                ),
            ),
        );
    }
}
