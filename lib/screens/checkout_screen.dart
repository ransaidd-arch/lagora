import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/barang_service.dart';
import '../services/pesanan_service.dart';

class CheckoutScreen extends StatefulWidget {
    const CheckoutScreen({super.key, required this.barang});

    final Map<String, Object?> barang;

    @override
    State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
    final _form = GlobalKey<FormState>();
    final _harga = TextEditingController();
    final _lokasi = TextEditingController();
    DateTime? _jadwal;

    @override
    void dispose() {
        _harga.dispose();
        _lokasi.dispose();
        super.dispose();
    }

    String _format(DateTime t) {
        String dua(int n) => n.toString().padLeft(2, '0');
        return '${dua(t.day)}/${dua(t.month)}/${t.year} ${dua(t.hour)}:${dua(t.minute)}';
    }

    void _pesan(String teks) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
    }

    Future<void> _pilihJadwal() async {
        final sekarang = DateTime.now();
        final tanggal = await showDatePicker(
            context: context,
            initialDate: sekarang,
            firstDate: sekarang,
            lastDate: sekarang.add(const Duration(days: 30)),
        );
        if (tanggal == null || !mounted) return;

        final jam = await showTimePicker(context: context, initialTime: TimeOfDay.now());
        if (jam == null || !mounted) return;

        setState(() {
            _jadwal = DateTime(
                tanggal.year,
                tanggal.month,
                tanggal.day,
                jam.hour,
                jam.minute,
            );
        });
    }

    Future<void> _buat() async {
        if (!_form.currentState!.validate()) return;
        if (_jadwal == null || _jadwal!.isBefore(DateTime.now())) {
            _pesan('Pilih jadwal COD yang belum lewat');
            return;
        }

        final user = await AuthService.currentUser();
        final berhasil = await PesananService.buat({
            'pembeli_id': user!['id'],
            'barang_id': widget.barang['id'],
            'harga_sepakat': int.parse(_harga.text.trim()),
            'lokasi_cod': _lokasi.text.trim(),
            'jadwal_cod': _format(_jadwal!),
            'tanggal': _format(DateTime.now()),
        });
        if (!mounted) return;

        _pesan(berhasil ? 'Pesanan berhasil dibuat' : 'Barang sudah dipesan orang lain');
        Navigator.popUntil(context, (route) => route.isFirst);
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(title: const Text('Checkout COD')),
            body: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                    key: _form,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                            Text('${widget.barang['nama']}'),
                            Text('Harga awal ${rupiah(widget.barang['harga'])}'),
                            const SizedBox(height: 16),
                            TextFormField(
                                controller: _harga,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(labelText: 'Harga sepakat'),
                                validator: (v) => (int.tryParse(v!.trim()) ?? 0) > 0
                                    ? null
                                    : 'Isi angka saja, lebih dari 0',
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                                controller: _lokasi,
                                decoration: const InputDecoration(labelText: 'Lokasi COD'),
                                validator: (v) =>
                                    v!.trim().isEmpty ? 'Lokasi wajib diisi' : null,
                            ),
                            const SizedBox(height: 16),
                            OutlinedButton.icon(
                                onPressed: _pilihJadwal,
                                icon: const Icon(Icons.calendar_today),
                                label: Text(
                                    _jadwal == null ? 'Pilih jadwal COD' : _format(_jadwal!),
                                ),
                            ),
                            const SizedBox(height: 24),
                            FilledButton(onPressed: _buat, child: const Text('Buat Pesanan')),
                        ],
                    ),
                ),
            ),
        );
    }
}
