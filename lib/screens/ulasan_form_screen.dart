import 'package:flutter/material.dart';

import '../services/ulasan_service.dart';
import '../widgets/field_berlabel.dart';

class UlasanFormScreen extends StatefulWidget {
    const UlasanFormScreen({super.key, this.pesananId, this.ulasan});

    final int? pesananId;
    final Map<String, Object?>? ulasan;

    @override
    State<UlasanFormScreen> createState() => _UlasanFormScreenState();
}

class _UlasanFormScreenState extends State<UlasanFormScreen> {
    final _form = GlobalKey<FormState>();
    late int _rating = widget.ulasan?['rating'] as int? ?? 0;
    late final _komentar = TextEditingController(
        text: '${widget.ulasan?['komentar'] ?? ''}',
    );

    @override
    void dispose() {
        _komentar.dispose();
        super.dispose();
    }

    Future<void> _simpan() async {
        if (_rating == 0) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Pilih jumlah bintang dulu')),
            );
            return;
        }
        if (!_form.currentState!.validate()) return;

        final komentar = _komentar.text.trim();
        if (widget.ulasan == null) {
            await UlasanService.tambah(widget.pesananId!, _rating, komentar);
        } else {
            await UlasanService.ubah(widget.ulasan!['id'] as int, _rating, komentar);
        }
        if (mounted) Navigator.pop(context);
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(
                title: Text(widget.ulasan == null ? 'Nilai Penjual' : 'Edit Ulasan'),
            ),
            body: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                    key: _form,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                            Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                    for (var i = 1; i <= 5; i++)
                                        IconButton(
                                            iconSize: 40,
                                            color: Colors.amber,
                                            onPressed: () => setState(() => _rating = i),
                                            icon: Icon(
                                                i <= _rating ? Icons.star : Icons.star_border,
                                            ),
                                        ),
                                ],
                            ),
                            const SizedBox(height: 16),
                            FieldBerlabel(
                                label: 'Komentar',
                                controller: _komentar,
                                hint: 'Ceritakan pengalaman transaksimu',
                                baris: 4,
                                validator: (v) => v.isEmpty ? 'Komentar wajib diisi' : null,
                            ),
                            const SizedBox(height: 24),
                            FilledButton(onPressed: _simpan, child: const Text('Simpan')),
                        ],
                    ),
                ),
            ),
        );
    }
}