import 'dart:async';

import 'package:flutter/material.dart';

import '../services/barang_service.dart';
import '../theme.dart';
import '../widgets/badge_barang.dart';
import '../widgets/kosong.dart';
import '../widgets/gambar_barang.dart';
import '../widgets/logo_lagora.dart';
import 'barang_detail_screen.dart';
import 'barang_form_screen.dart';

class BarangList extends StatefulWidget {
    const BarangList({
        super.key,
        required this.penjual,
        this.lokasi,
        this.onResetLokasi,
        this.onPilihLokasi,
        this.onBukaFaq,
    });

    final bool penjual;
    final String? lokasi;
    final VoidCallback? onResetLokasi;
    final VoidCallback? onPilihLokasi;
    final VoidCallback? onBukaFaq;

    @override
    State<BarangList> createState() => _BarangListState();
}

class _BarangListState extends State<BarangList> {
    final _cariCtrl = TextEditingController();
    final _bannerCtrl = PageController();
    List<Map<String, Object?>>? _barang;
    List<Map<String, Object?>> _kategori = [];
    String _cari = '';
    int? _kategoriId;
    int _halamanBanner = 0;
    Timer? _timerBanner;

    static const _bannerInfo = [
        ('Pilihan untuk rumah', 'Temukan furnitur dan perlengkapan rumah.', Icons.chair_alt_rounded, Color(0xFF95D5B2), Color(0xFF0F2A1D)),
        ('Elektronik bekas', 'Cari gadget sesuai kebutuhan dan budget.', Icons.devices_other_outlined, Color(0xFF0F2A1D), Colors.white),
        ('Buku & hobi', 'Temukan bacaan dan koleksi favoritmu.', Icons.menu_book_outlined, Color(0xFFDCEBDD), Color(0xFF0F2A1D)),
    ];

    bool get _adaFilter => _cari.isNotEmpty || _kategoriId != null || widget.lokasi != null;

    @override
    void initState() {
        super.initState();
        _muat();
        if (!widget.penjual) {
            _timerBanner = Timer.periodic(const Duration(seconds: 4), (_) {
                if (!_bannerCtrl.hasClients) return;
                _bannerCtrl.animateToPage(
                    (_halamanBanner + 1) % _bannerInfo.length,
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeInOut,
                );
            });
        }
    }

    @override
    void didUpdateWidget(BarangList lama) {
        super.didUpdateWidget(lama);
        if (lama.lokasi != widget.lokasi) _muat();
    }

    @override
    void dispose() {
        _cariCtrl.dispose();
        _bannerCtrl.dispose();
        _timerBanner?.cancel();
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
                : SizedBox(width: 88, height: 88, child: gambarBarang(path)),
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
        void detail() => _buka(BarangDetailScreen(barang: b));
        return Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
                onTap: detail,
                child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                            ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: SizedBox(
                                    width: double.infinity,
                                    height: 90,
                                    child: foto == null
                                        ? const ColoredBox(
                                            color: Color(0xFFDCEBDD),
                                            child: Icon(Icons.image_outlined, color: teksRedup),
                                        )
                                        : gambarBarang(foto),
                                ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                                '${b['nama']}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12, height: 1.15, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 2),
                            Text(
                                rupiah(b['harga']),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: hijauTua),
                            ),
                            const SizedBox(height: 3),
                            Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F1),
                                    borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                    '${b['kondisi']}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 10, color: hijauTua),
                                ),
                            ),
                            const SizedBox(height: 3),
                            Row(
                                children: [
                                    const Icon(Icons.location_on_outlined, size: 13, color: hijauTua),
                                    const SizedBox(width: 2),
                                    Expanded(
                                        child: Text(
                                            '${b['lokasi']}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(fontSize: 10, color: teksRedup),
                                        ),
                                    ),
                                ],
                            ),
                            const SizedBox(height: 4),
                            SizedBox(
                                width: double.infinity,
                                height: 28,
                                child: OutlinedButton(
                                    onPressed: detail,
                                    style: OutlinedButton.styleFrom(
                                        padding: EdgeInsets.zero,
                                        visualDensity: VisualDensity.compact,
                                        minimumSize: const Size(0, 28),
                                    ),
                                    child: const Text('Detail Produk', style: TextStyle(fontSize: 11)),
                                ),
                            ),
                        ],
                    ),
                ),
            ),
        );
    }

    Widget _bannerBeranda() {
        return Container(
            height: 136,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(22)),
            child: Stack(children: [
                PageView.builder(
                    controller: _bannerCtrl,
                    itemCount: _bannerInfo.length,
                    onPageChanged: (index) => setState(() => _halamanBanner = index),
                    itemBuilder: (context, index) {
                        final info = _bannerInfo[index];
                        final terang = index == 1;
                        return Stack(fit: StackFit.expand, children: [
                            ColoredBox(color: info.$4),
                            Positioned(
                                right: -30,
                                bottom: -40,
                                child: Container(
                                    width: 150,
                                    height: 150,
                                    decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: index == 0 ? hijauTua : const Color(0xFF2D6A4F),
                                    ),
                                ),
                            ),
                            Positioned(
                                right: 18,
                                bottom: 18,
                                child: Icon(info.$3, size: 68, color: Colors.white),
                            ),
                            Padding(
                                padding: const EdgeInsets.fromLTRB(18, 12, 98, 12),
                                child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                        Text(
                                            info.$1,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(color: info.$5, fontSize: 18, fontWeight: FontWeight.w800),
                                        ),
                                        Text(
                                            info.$2,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(color: info.$5, fontSize: 12, height: 1.25),
                                        ),
                                        SizedBox(
                                            height: 32,
                                            child: FilledButton(
                                                style: FilledButton.styleFrom(
                                                    backgroundColor: terang ? hijauMuda : hijauTua,
                                                    foregroundColor: terang ? teksUtama : Colors.white,
                                                    padding: const EdgeInsets.symmetric(horizontal: 18),
                                                    minimumSize: const Size(0, 32),
                                                ),
                                                onPressed: () {
                                                    _cariCtrl.clear();
                                                    _cari = '';
                                                    _kategoriId = null;
                                                    _muat();
                                                },
                                                child: const Text('Jelajahi', style: TextStyle(fontSize: 12)),
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                        ]);
                    },
                ),
                Positioned(
                    bottom: 10,
                    right: 16,
                    child: Row(
                        children: [
                            for (var i = 0; i < _bannerInfo.length; i++)
                                AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    width: _halamanBanner == i ? 18 : 6,
                                    height: 6,
                                    margin: const EdgeInsets.symmetric(horizontal: 3),
                                    decoration: BoxDecoration(
                                        color: _halamanBanner == i ? Colors.white : Colors.white70,
                                        borderRadius: BorderRadius.circular(8),
                                    ),
                                ),
                        ],
                    ),
                ),
            ]),
        );
    }

    Widget _kolomPencarian() {
        return TextField(
            controller: _cariCtrl,
            decoration: InputDecoration(
                hintText: 'Cari barang',
                prefixIcon: const Icon(Icons.search, color: hijauTua),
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
            onChanged: (value) {
                _cari = value.trim();
                _muat();
            },
        );
    }

    Widget _headerPembeli() {
        return SafeArea(
            bottom: false,
            child: Container(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                decoration: const BoxDecoration(
                    color: Color(0xFF1B4332),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
                ),
                child: Column(children: [
                    Row(children: [
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                    const LogoLagora(ukuran: 24, warna: Colors.white),
                                    const SizedBox(height: 4),
                                    InkWell(
                                        onTap: widget.onPilihLokasi,
                                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                                            const Icon(Icons.location_on_outlined, size: 15, color: Color(0xFFCDE5D5)),
                                            const SizedBox(width: 3),
                                            Flexible(
                                                child: Text(
                                                    widget.lokasi ?? 'Semua lokasi',
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: const TextStyle(color: Color(0xFFCDE5D5), fontSize: 12),
                                                ),
                                            ),
                                            const Icon(Icons.keyboard_arrow_down, size: 17, color: Color(0xFFCDE5D5)),
                                        ]),
                                    ),
                                ],
                            ),
                        ),
                        const SizedBox(width: 8),
                        Material(
                            color: const Color(0xFF2D6A4F),
                            borderRadius: BorderRadius.circular(16),
                            child: IconButton(
                                tooltip: 'Bantuan',
                                onPressed: widget.onBukaFaq,
                                icon: const Icon(Icons.help_outline, color: Colors.white),
                            ),
                        ),
                    ]),
                    const SizedBox(height: 14),
                    _kolomPencarian(),
                ]),
            ),
        );
    }

    Widget _judulBeranda(String judul, String aksi, VoidCallback onAksi) {
        return Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(children: [
                Expanded(child: Text(judul, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold))),
                TextButton(onPressed: onAksi, child: Text(aksi, style: const TextStyle(color: teksRedup))),
            ]),
        );
    }

    IconData _ikonKategori(String nama) {
        final teks = nama.toLowerCase();
        if (teks.contains('elektronik')) return Icons.devices_other_outlined;
        if (teks.contains('fashion')) return Icons.checkroom_outlined;
        if (teks.contains('olahraga')) return Icons.sports_soccer_outlined;
        if (teks.contains('furniture')) return Icons.chair_alt_outlined;
        if (teks.contains('rumah') || teks.contains('dapur')) return Icons.kitchen_outlined;
        if (teks.contains('buku') || teks.contains('hobi')) return Icons.menu_book_outlined;
        if (teks.contains('otomotif')) return Icons.directions_car_outlined;
        if (teks.contains('bayi') || teks.contains('anak')) return Icons.child_care_outlined;
        if (teks.contains('kecantikan')) return Icons.spa_outlined;
        if (teks.contains('hewan')) return Icons.pets_outlined;
        if (teks.contains('tanaman')) return Icons.yard_outlined;
        if (teks.contains('musik')) return Icons.music_note_outlined;
        if (teks.contains('kantor')) return Icons.work_outline;
        if (teks.contains('koleksi')) return Icons.collections_bookmark_outlined;
        return Icons.category_outlined;
    }

    Widget _ikonKategoriKecil({
        required String nama,
        required IconData ikon,
        required VoidCallback onTap,
        bool dipilih = false,
    }) {
        return InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
                height: 82,
                child: Column(mainAxisAlignment: MainAxisAlignment.start, children: [
                    Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                            color: dipilih ? const Color(0xFFDCEBDD) : const Color(0xFFF2F6F3),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: dipilih ? hijauMuda : garis),
                        ),
                        child: Icon(ikon, size: 20, color: hijauTua),
                    ),
                    const SizedBox(height: 5),
                    Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Text(
                            nama,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 10, height: 1.1, color: teksUtama),
                        ),
                    ),
                ]),
            ),
        );
    }

    void _pilihKategori(int? id) {
        setState(() => _kategoriId = id);
        _muat();
    }

    void _bukaSemuaKategori() {
        showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            showDragHandle: true,
            builder: (context) => _SemuaKategoriSheet(
                kategori: _kategori,
                kategoriTerpilih: _kategoriId,
                ikon: _ikonKategori,
                onPilih: (id) {
                    Navigator.pop(context);
                    _pilihKategori(id);
                },
            ),
        );
    }

    Widget _berandaPembeli(List<Map<String, Object?>> barang) {
        return ListView(
            padding: EdgeInsets.only(bottom: 92 + MediaQuery.paddingOf(context).bottom),
            children: [
                _bannerBeranda(),
                _judulBeranda('Kategori', 'Lihat semua', _bukaSemuaKategori),
                Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: GridView.count(
                        crossAxisCount: 4,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 0.88,
                        children: [
                            for (final kategori in _kategori.take(7))
                                _ikonKategoriKecil(
                                    nama: '${kategori['nama']}',
                                    ikon: _ikonKategori('${kategori['nama']}'),
                                    dipilih: _kategoriId == kategori['id'],
                                    onTap: () => _pilihKategori(kategori['id'] as int),
                                ),
                            _ikonKategoriKecil(
                                nama: 'Lainnya',
                                ikon: Icons.more_horiz,
                                onTap: _bukaSemuaKategori,
                            ),
                        ],
                    ),
                ),
                const SizedBox(height: 16),
                _judulBeranda('Baru diunggah', 'Lihat semua', () {
                    _cariCtrl.clear();
                    _cari = '';
                    setState(() => _kategoriId = null);
                    _muat();
                }),
                if (barang.isEmpty)
                    Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Kosong(
                            ikon: _adaFilter ? Icons.search_off : Icons.inventory_2_outlined,
                            judul: _adaFilter ? 'Tidak ada barang yang cocok' : 'Belum ada barang',
                            teks: _adaFilter
                                ? 'Coba ubah pencarian, kategori, atau lokasi.'
                                : 'Barang yang dijual akan muncul di sini.',
                            tombol: _adaFilter ? 'Reset filter' : null,
                            onTombol: _adaFilter ? _reset : null,
                        ),
                    )
                else
                    GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            mainAxisExtent: 236,
                        ),
                        itemCount: barang.length,
                        itemBuilder: (_, i) => _kartu(barang[i]),
                    ),
            ],
        );
    }

    Widget _isi() {
        final barang = _barang;
        if (barang == null) return const Center(child: CircularProgressIndicator());
        if (!widget.penjual && !_adaFilter) return _berandaPembeli(barang);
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
            return _berandaPembeli(barang);
        }
        return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88) + EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
            children: barang.map(_item).toList(),
        );
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            backgroundColor: widget.penjual ? krem : const Color(0xFF1B4332),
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
                    widget.penjual
                        ? Padding(
                            padding: const EdgeInsets.all(16),
                            child: _kolomPencarian(),
                        )
                        : _headerPembeli(),
                    if (widget.penjual) SingleChildScrollView(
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
                    if (widget.penjual) const SizedBox(height: 4),
                    Expanded(
                        child: ColoredBox(color: krem, child: _isi()),
                    ),
                ],
            ),
        );
    }
}

class _SemuaKategoriSheet extends StatelessWidget {
    const _SemuaKategoriSheet({
        required this.kategori,
        required this.kategoriTerpilih,
        required this.ikon,
        required this.onPilih,
    });

    final List<Map<String, Object?>> kategori;
    final int? kategoriTerpilih;
    final IconData Function(String nama) ikon;
    final ValueChanged<int?> onPilih;

    @override
    Widget build(BuildContext context) {
        return SafeArea(
            child: SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.72,
                child: Column(children: [
                    const Padding(
                        padding: EdgeInsets.fromLTRB(20, 8, 20, 16),
                        child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                                'Pilih kategori',
                                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                        ),
                    ),
                    Expanded(
                        child: GridView.count(
                            crossAxisCount: 4,
                            mainAxisSpacing: 4,
                            crossAxisSpacing: 4,
                            childAspectRatio: 0.88,
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                            children: [
                                _ikonKategoriKecil(
                                    nama: 'Semua',
                                    ikon: Icons.grid_view_rounded,
                                    dipilih: kategoriTerpilih == null,
                                    onTap: () => onPilih(null),
                                ),
                                for (final item in kategori)
                                    _ikonKategoriKecil(
                                        nama: '${item['nama']}',
                                        ikon: ikon('${item['nama']}'),
                                        dipilih: kategoriTerpilih == item['id'],
                                        onTap: () => onPilih(item['id'] as int),
                                    ),
                            ],
                        ),
                    ),
                ]),
            ),
        );
    }

    Widget _ikonKategoriKecil({
        required String nama,
        required IconData ikon,
        required VoidCallback onTap,
        bool dipilih = false,
    }) {
        return InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
                height: 82,
                child: Column(mainAxisAlignment: MainAxisAlignment.start, children: [
                    Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                            color: dipilih ? const Color(0xFFDCEBDD) : const Color(0xFFF2F6F3),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: dipilih ? hijauMuda : garis),
                        ),
                        child: Icon(ikon, size: 20, color: hijauTua),
                    ),
                    const SizedBox(height: 5),
                    Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Text(
                            nama,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 10, height: 1.1, color: teksUtama),
                        ),
                    ),
                ]),
            ),
        );
    }
}
