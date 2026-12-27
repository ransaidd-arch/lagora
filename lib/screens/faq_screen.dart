import 'package:flutter/material.dart';

import '../theme.dart';

class _TanyaJawab {
  const _TanyaJawab(this.kategori, this.tanya, this.jawab);
  final String kategori;
  final String tanya;
  final String jawab;
}

const _daftarFaq = [
  _TanyaJawab(
    'Akun',
    'Apa itu Lagora?',
    'Lagora membantu pembeli menemukan barang bekas layak pakai dari penjual di berbagai kota dan kabupaten.',
  ),
  _TanyaJawab(
    'Akun',
    'Bagaimana cara membuat akun pembeli?',
    'Buka Daftar, pilih Pembeli, isi data yang diminta, lalu masuk menggunakan email dan kata sandi tersebut.',
  ),
  _TanyaJawab(
    'Penjual',
    'Bagaimana cara mendaftar sebagai penjual?',
    'Pilih Penjual pada halaman daftar, isi data akun, dan unggah gambar kartu identitas yang jelas. Pendaftaran akan menunggu pemeriksaan admin.',
  ),
  _TanyaJawab(
    'Penjual',
    'Kapan akun penjual bisa digunakan?',
    'Akun penjual dapat digunakan setelah admin menyetujui pendaftaran. Selama status masih menunggu, login sebagai penjual belum tersedia.',
  ),
  _TanyaJawab(
    'Penjual',
    'Berapa foto yang wajib dipasang saat menambahkan barang?',
    'Setiap barang wajib memiliki minimal 2 foto dan maksimal 5 foto.',
  ),
  _TanyaJawab(
    'Penjual',
    'Bagaimana cara mengubah barang yang sudah diposting?',
    'Buka tab Barang pada akun penjual, lalu pilih Edit pada barang yang ingin diperbarui.',
  ),
  _TanyaJawab(
    'Pembeli',
    'Bagaimana cara mencari barang berdasarkan lokasi?',
    'Di beranda pembeli, tekan pilihan lokasi di bagian atas, cari kota atau kabupaten, lalu pilih lokasi untuk menyaring barang.',
  ),
  _TanyaJawab(
    'Pembeli',
    'Bagaimana cara memesan barang?',
    'Buka detail barang yang tersedia, pilih aksi pemesanan, lalu lengkapi lokasi dan jadwal COD pada halaman checkout.',
  ),
  _TanyaJawab(
    'Transaksi',
    'Apa yang terjadi setelah pesanan dibuat?',
    'Penjual dapat mengonfirmasi atau menolak pesanan. Perkembangan pesanan bisa dilihat pada tab Pesanan saya.',
  ),
  _TanyaJawab(
    'Transaksi',
    'Bagaimana cara memberi ulasan?',
    'Setelah pesanan selesai, buka detail pesanan dan gunakan pilihan untuk memberikan ulasan jika tersedia.',
  ),
  _TanyaJawab(
    'Akun',
    'Saya lupa kata sandi. Apa yang harus dilakukan?',
    'Fitur pemulihan kata sandi belum tersedia di aplikasi. Gunakan akun yang masih dapat diakses atau hubungi pengelola Lagora.',
  ),
];

void bukaFaq(BuildContext context) {
  Navigator.push(context, MaterialPageRoute(builder: (_) => const FaqScreen()));
}

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final _cari = TextEditingController();
  String _kategori = 'Semua';

  static const _kategoriTersedia = ['Semua', 'Akun', 'Penjual', 'Pembeli', 'Transaksi'];

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final kata = _cari.text.trim().toLowerCase();
    final hasil = _daftarFaq.where((faq) {
      final cocokKategori = _kategori == 'Semua' || faq.kategori == _kategori;
      final cocokKata = kata.isEmpty ||
          faq.tanya.toLowerCase().contains(kata) ||
          faq.jawab.toLowerCase().contains(kata);
      return cocokKategori && cocokKata;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Pusat Bantuan & FAQ')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: TextField(
            controller: _cari,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Cari pertanyaan',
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
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              for (final kategori in _kategoriTersedia)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(kategori),
                    selected: _kategori == kategori,
                    onSelected: (_) => setState(() => _kategori = kategori),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: hasil.isEmpty
              ? const Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.search_off, size: 42, color: teksRedup),
                    SizedBox(height: 10),
                    Text('Pertanyaan tidak ditemukan'),
                  ]),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: hasil.length,
                  itemBuilder: (_, index) {
                    final faq = hasil[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ExpansionTile(
                        leading: const Icon(Icons.help_outline, color: hijauTua),
                        title: Text(faq.tanya, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(faq.kategori, style: const TextStyle(color: teksRedup, fontSize: 12)),
                        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        expandedCrossAxisAlignment: CrossAxisAlignment.start,
                        children: [Text(faq.jawab, style: const TextStyle(height: 1.45, color: teksRedup))],
                      ),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}
