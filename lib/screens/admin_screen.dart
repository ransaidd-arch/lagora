import 'dart:io';

import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key, this.filterAwal = 'menunggu', this.semuaData = false});

  final String filterAwal;
  final bool semuaData;

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  static const _status = ['menunggu', 'disetujui', 'ditolak', 'semua'];
  static const _label = {
    'menunggu': 'Menunggu',
    'disetujui': 'Disetujui',
    'ditolak': 'Ditolak',
    'semua': 'Semua',
  };

  late String _filter = widget.filterAwal;
  final _cari = TextEditingController();
  bool _memuat = true;
  List<Map<String, Object?>> _semua = [];

  List<Map<String, Object?>> get _terlihat {
    final status = widget.semuaData ? _filter : 'menunggu';
    final kata = _cari.text.trim().toLowerCase();
    return _semua.where((akun) {
      final cocokStatus = status == 'semua' || akun['status_verifikasi'] == status;
      final cocokKata = kata.isEmpty ||
          '${akun['nama']}'.toLowerCase().contains(kata) ||
          '${akun['email']}'.toLowerCase().contains(kata);
      return cocokStatus && cocokKata;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _muat();
  }

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  Future<void> _muat() async {
    setState(() => _memuat = true);
    final data = await AuthService.daftarPenjual();
    if (!mounted) return;
    setState(() {
      _semua = data;
      _memuat = false;
    });
  }

  Future<void> _ubah(Map<String, Object?> akun, String status) async {
    final disetujui = status == 'disetujui';
    final lanjut = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(disetujui ? 'Setujui pendaftaran?' : 'Tolak pendaftaran?'),
        content: Text('Pendaftaran ${akun['nama']} akan ${disetujui ? 'diaktifkan' : 'ditolak'}.') ,
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(disetujui ? 'Setujui' : 'Tolak'),
          ),
        ],
      ),
    );
    if (lanjut != true) return;
    await AuthService.ubahStatusPenjual(akun['id'] as int, status);
    await _muat();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(disetujui ? 'Akun penjual disetujui' : 'Pendaftaran ditolak')),
    );
  }

  void _lihatId(String? path) {
    if (path == null || path.isEmpty) return;
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(20),
        child: Stack(
          children: [
            InteractiveViewer(
              child: Image.file(File(path), fit: BoxFit.contain),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: IconButton.filledTonal(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ringkasan(String status, String judul, IconData ikon) {
    final jumlah = status == 'semua'
        ? _semua.length
        : _semua.where((akun) => akun['status_verifikasi'] == status).length;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: garis),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(ikon, color: hijauTua, size: 20),
          const SizedBox(height: 8),
          Text('$jumlah', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(judul, style: const TextStyle(fontSize: 11, color: teksRedup)),
        ]),
      ),
    );
  }

  Widget _kartu(Map<String, Object?> akun) {
    final status = '${akun['status_verifikasi']}';
    final pending = status == 'menunggu';
    final idPath = akun['id_card_path'] as String?;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            CircleAvatar(
              backgroundColor: hijauTua,
              foregroundColor: Colors.white,
              child: Text('${akun['nama']}'.isEmpty ? '?' : '${akun['nama']}'.substring(0, 1).toUpperCase()),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${akun['nama']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 3),
              Text('${akun['email']}', style: const TextStyle(color: teksRedup)),
              Text('${akun['no_wa']}', style: const TextStyle(color: teksRedup, fontSize: 13)),
            ])),
            Chip(
              label: Text(_label[status] ?? status),
              visualDensity: VisualDensity.compact,
              backgroundColor: status == 'disetujui'
                  ? const Color(0xFFE0F0E5)
                  : status == 'ditolak'
                      ? const Color(0xFFFCE8E6)
                      : const Color(0xFFFFF1D6),
            ),
          ]),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: idPath == null ? null : () => _lihatId(idPath),
              icon: const Icon(Icons.badge_outlined),
              label: Text(idPath == null ? 'Foto ID tidak tersedia' : 'Lihat foto ID'),
            ),
          ),
          if (pending) Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _ubah(akun, 'ditolak'),
                icon: const Icon(Icons.close),
                label: const Text('Tolak'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _ubah(akun, 'disetujui'),
                icon: const Icon(Icons.check),
                label: const Text('Setujui'),
              ),
            ),
          ]),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final daftar = _terlihat;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Row(children: [
          _ringkasan('menunggu', 'Menunggu', Icons.hourglass_top_rounded),
          const SizedBox(width: 8),
          _ringkasan('disetujui', 'Disetujui', Icons.verified_outlined),
          const SizedBox(width: 8),
          _ringkasan('ditolak', 'Ditolak', Icons.block_outlined),
        ]),
      ),
      if (widget.semuaData) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: TextField(
            controller: _cari,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Cari nama atau email penjual',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _cari.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () { _cari.clear(); setState(() {}); },
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
        ),
        SizedBox(
          height: 42,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              for (final status in _status)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(_label[status]!),
                    selected: _filter == status,
                    onSelected: (_) => setState(() => _filter = status),
                  ),
                ),
            ],
          ),
        ),
      ] else
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Pendaftaran yang menunggu keputusan admin'),
          ),
        ),
      const SizedBox(height: 8),
      Expanded(
        child: _memuat
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _muat,
                child: daftar.isEmpty
                    ? ListView(children: const [
                        SizedBox(height: 120),
                        Icon(Icons.inbox_outlined, size: 44, color: teksRedup),
                        SizedBox(height: 10),
                        Center(child: Text('Tidak ada pendaftaran pada kategori ini')),
                      ])
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: daftar.length,
                        itemBuilder: (_, index) => _kartu(daftar[index]),
                      ),
              ),
      ),
    ]);
  }
}
