import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/barang_service.dart';
import '../services/pesanan_service.dart';
import '../services/ulasan_service.dart';
import '../theme.dart';
import '../widgets/field_berlabel.dart';
import '../widgets/gambar_barang.dart';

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
    String _namaPenjual = '';
    bool _setujuCOD = false;

    @override
    void initState() {
        super.initState();
        UlasanService.info(widget.barang['penjual_id'] as int).then((info) {
            if (mounted) setState(() => _namaPenjual = '${info['nama']}');
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _tampilkanPeringatanCOD();
        });
    }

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

    Future<void> _tampilkanPeringatanCOD() async {
        var setuju = false;
        final hasil = await showDialog<bool>(
            context: context,
            builder: (context) => StatefulBuilder(
                builder: (context, setDialogState) => AlertDialog(
                    scrollable: true,
                    icon: const Icon(Icons.handshake_outlined, color: hijauTua, size: 34),
                    title: const Text('Komitmen transaksi COD'),
                    content: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                            const Text(
                                'Dengan memesan barang, kamu bertanggung jawab untuk datang ke lokasi pada jadwal COD yang disepakati. Jika berhalangan, segera hubungi penjual.',
                                style: TextStyle(height: 1.4),
                            ),
                            const SizedBox(height: 12),
                            CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                controlAffinity: ListTileControlAffinity.leading,
                                title: const Text('Saya setuju'),
                                value: setuju,
                                onChanged: (nilai) => setDialogState(() => setuju = nilai ?? false),
                            ),
                        ],
                    ),
                    actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Nanti saja'),
                        ),
                        FilledButton(
                            onPressed: setuju ? () => Navigator.pop(context, true) : null,
                            child: const Text('Lanjutkan'),
                        ),
                    ],
                ),
            ),
        );
        if (mounted && hasil == true) setState(() => _setujuCOD = true);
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
        if (!_setujuCOD) {
            _pesan('Setujui komitmen COD terlebih dahulu');
            return;
        }
        if (!_form.currentState!.validate()) return;
        if (_jadwal == null || _jadwal!.isBefore(DateTime.now())) {
            _pesan('Pilih jadwal COD yang belum lewat');
            return;
        }

        final user = await AuthService.currentUser();
        final berhasil = await PesananService.buat({
            'pembeli_id': user!['id'],
            'barang_id': widget.barang['id'],
            'harga_sepakat': int.parse(_harga.text.replaceAll('.', '')),
            'lokasi_cod': _lokasi.text.trim(),
            'jadwal_cod': _format(_jadwal!),
            'tanggal': _format(DateTime.now()),
        });
        if (!mounted) return;

        _pesan(berhasil ? 'Pesanan berhasil dibuat' : 'Barang sudah dipesan orang lain');
        Navigator.popUntil(context, (route) => route.isFirst);
    }

    Widget _kartuBarang() {
        final foto = (widget.barang['foto_path'] as String?)?.split('|').first;
        return Card(
            child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                    children: [
                        ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: foto == null
                                ? Container(
                                width: 64,
                                height: 64,
                                color: const Color(0xFFEFF2EC),
                            )
                                : SizedBox(width: 64, height: 64, child: gambarBarang(foto)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                    Text(
                                        '${widget.barang['nama']}',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                        'Penjual: $_namaPenjual',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 13, color: teksRedup),
                                    ),
                                    Text(
                                        'Harga awal ${rupiah(widget.barang['harga'])}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: hijauTua,
                                        ),
                                    ),
                                ],
                            ),
                        ),
                    ],
                ),
            ),
        );
    }

    Widget _fieldJadwal() {
        return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
                const Text('Jadwal COD', style: TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _pilihJadwal,
                    child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: garis),
                        ),
                        child: Row(
                            children: [
                                Expanded(
                                    child: Text(
                                        _jadwal == null ? 'Pilih tanggal dan jam' : _format(_jadwal!),
                                        style: TextStyle(
                                            color: _jadwal == null
                                                ? teksRedup.withValues(alpha: 0.6)
                                                : teksUtama,
                                        ),
                                    ),
                                ),
                                const Icon(Icons.calendar_today_outlined, size: 18, color: teksRedup),
                            ],
                        ),
                    ),
                ),
            ],
        );
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(
                titleSpacing: 0,
                title: const Text(
                    'Buat pesanan',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
            ),
            body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                    key: _form,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                            _kartuBarang(),
                            const SizedBox(height: 8),
                            FieldBerlabel(
                                label: 'Harga sepakat',
                                controller: _harga,
                                hint: 'Contoh: 175.000',
                                bantuan: 'Isi harga hasil nego lewat WhatsApp',
                                keyboard: TextInputType.number,
                                format: [FormatRibuan()],
                                validator: (v) => (int.tryParse(v.replaceAll('.', '')) ?? 0) > 0
                                    ? null
                                    : 'Isi angka saja, lebih dari 0',
                            ),
                            const SizedBox(height: 20),
                            FieldBerlabel(
                                label: 'Lokasi COD',
                                controller: _lokasi,
                                hint: 'Contoh: Gerbang kampus',
                                bantuan: 'Masukkan tempat yang sudah disepakati lewat WhatsApp',
                                validator: (v) => v.isEmpty ? 'Lokasi COD wajib diisi' : null,
                            ),
                            const SizedBox(height: 20),
                            _fieldJadwal(),
                            const SizedBox(height: 20),
                            Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                    color: const Color(0xFFEFF2EC),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: garis),
                                ),
                                child: const Row(
                                    children: [
                                        Icon(Icons.payments_outlined, color: hijauTua),
                                        SizedBox(width: 12),
                                        Text(
                                            'Bayar tunai saat bertemu',
                                            style: TextStyle(fontWeight: FontWeight.w500),
                                        ),
                                    ],
                                ),
                            ),
                            const SizedBox(height: 12),
                            Card(
                                child: CheckboxListTile(
                                    value: _setujuCOD,
                                    controlAffinity: ListTileControlAffinity.leading,
                                    activeColor: hijauTua,
                                    title: const Text(
                                        'Saya setuju',
                                        style: TextStyle(fontWeight: FontWeight.w600),
                                    ),
                                    subtitle: const Text(
                                        'Saya bertanggung jawab untuk hadir pada jadwal COD yang disepakati.',
                                    ),
                                    onChanged: (nilai) => setState(() => _setujuCOD = nilai ?? false),
                                ),
                            ),
                        ],
                    ),
                ),
            ),
            bottomNavigationBar: Padding(
                padding: const EdgeInsets.all(16),
                child: SafeArea(
                    top: false,
                    child: FilledButton(
                        onPressed: _setujuCOD ? _buat : null,
                        child: const Text('Pesan Sekarang'),
                    ),
                ),
            ),
        );
    }
}
