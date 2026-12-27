class DemoPenjual {
    const DemoPenjual({
        required this.nama,
        required this.email,
        required this.noWa,
        required this.password,
    });

    final String nama;
    final String email;
    final String noWa;
    final String password;
}

class DemoPembeli {
    const DemoPembeli({
        required this.nama,
        required this.email,
        required this.noWa,
        required this.password,
    });

    final String nama;
    final String email;
    final String noWa;
    final String password;
}

class DemoBarang {
    const DemoBarang({
        required this.penjualEmail,
        required this.kategori,
        required this.nama,
        required this.harga,
        required this.kondisi,
        required this.deskripsi,
        required this.lokasi,
        required this.slug,
    });

    final String penjualEmail;
    final String kategori;
    final String nama;
    final int harga;
    final String kondisi;
    final String deskripsi;
    final String lokasi;
    final String slug;

    String get fotoPath => List.generate(
        3,
        (index) => 'assets/demo_products/${slug}_${index + 1}.jpg',
    ).join('|');
}

class DemoRiwayatPesanan {
    const DemoRiwayatPesanan({
        required this.penjualEmail,
        required this.pembeliEmail,
        required this.slugBarang,
        required this.hargaSepakat,
        required this.lokasiCod,
        required this.jadwalCod,
        required this.tanggal,
        required this.rating,
        required this.komentar,
        required this.balasan,
    });

    final String penjualEmail;
    final String pembeliEmail;
    final String slugBarang;
    final int hargaSepakat;
    final String lokasiCod;
    final String jadwalCod;
    final String tanggal;
    final int rating;
    final String komentar;
    final String balasan;
}

const demoPenjual = [
    DemoPenjual(
        nama: 'Raka Pratama',
        email: 'demo.raka@lagora.com',
        noWa: '6281111111111',
        password: 'lagora123',
    ),
    DemoPenjual(
        nama: 'Nadia Putri',
        email: 'demo.nadia@lagora.com',
        noWa: '6281222222222',
        password: 'lagora123',
    ),
];

const demoPembeli = DemoPembeli(
    nama: 'Pembeli Demo',
    email: 'demo.pembeli@lagora.com',
    noWa: '6281333333333',
    password: 'lagora123',
);

const demoPelangganTambahan = [
    DemoPembeli(
        nama: 'Dewi Lestari',
        email: 'demo.dewi@lagora.com',
        noWa: '6281444444444',
        password: 'lagora123',
    ),
    DemoPembeli(
        nama: 'Bima Saputra',
        email: 'demo.bima@lagora.com',
        noWa: '6281555555555',
        password: 'lagora123',
    ),
];

const demoBarang = [
    DemoBarang(
        penjualEmail: 'demo.raka@lagora.com',
        kategori: 'Elektronik',
        nama: 'iPhone 13 128GB',
        harga: 6250000,
        kondisi: 'Seperti Baru',
        deskripsi: 'Kamera jernih, Face ID dan seluruh tombol berfungsi. Termasuk kabel charger dan casing.',
        lokasi: 'Solo',
        slug: 'iphone-13',
    ),
    DemoBarang(
        penjualEmail: 'demo.raka@lagora.com',
        kategori: 'Elektronik',
        nama: 'Laptop 14 Inci untuk Kuliah',
        harga: 4850000,
        kondisi: 'Bekas',
        deskripsi: 'Laptop untuk kuliah dan kerja ringan. Baterai masih awet, charger bawaan ikut.',
        lokasi: 'Boyolali',
        slug: 'laptop-vivobook',
    ),
    DemoBarang(
        penjualEmail: 'demo.raka@lagora.com',
        kategori: 'Elektronik',
        nama: 'Headset Bluetooth Over Ear',
        harga: 325000,
        kondisi: 'Seperti Baru',
        deskripsi: 'Suara seimbang, bantalan bersih, dan baterai tahan untuk pemakaian harian.',
        lokasi: 'Solo',
        slug: 'headset-wireless',
    ),
    DemoBarang(
        penjualEmail: 'demo.raka@lagora.com',
        kategori: 'Elektronik',
        nama: 'Keyboard Mechanical TKL',
        harga: 450000,
        kondisi: 'Bekas',
        deskripsi: 'Layout ringkas 87 tombol, semua switch normal. Kabel USB sudah termasuk.',
        lokasi: 'Klaten',
        slug: 'keyboard-mechanical',
    ),
    DemoBarang(
        penjualEmail: 'demo.raka@lagora.com',
        kategori: 'Fashion',
        nama: 'Jaket Casual Pria',
        harga: 180000,
        kondisi: 'Seperti Baru',
        deskripsi: 'Jaket denim warna biru gelap, ukuran L. Tidak ada sobek atau noda.',
        lokasi: 'Solo',
        slug: 'jaket-denim',
    ),
    DemoBarang(
        penjualEmail: 'demo.raka@lagora.com',
        kategori: 'Fashion',
        nama: 'Sepatu Lari Ukuran 42',
        harga: 320000,
        kondisi: 'Bekas',
        deskripsi: 'Sol masih tebal dan nyaman dipakai jogging. Sudah dibersihkan sebelum dijual.',
        lokasi: 'Boyolali',
        slug: 'sepatu-lari',
    ),
    DemoBarang(
        penjualEmail: 'demo.raka@lagora.com',
        kategori: 'Fashion',
        nama: 'Tas Selempang Kulit',
        harga: 275000,
        kondisi: 'Seperti Baru',
        deskripsi: 'Kompartemen rapi, tali dapat diatur, dan resleting bekerja dengan lancar.',
        lokasi: 'Solo',
        slug: 'tas-selempang',
    ),
    DemoBarang(
        penjualEmail: 'demo.raka@lagora.com',
        kategori: 'Fashion',
        nama: 'Jam Tangan Analog',
        harga: 540000,
        kondisi: 'Bekas',
        deskripsi: 'Mesin berjalan normal, kaca bersih, dan strap masih nyaman dipakai.',
        lokasi: 'Klaten',
        slug: 'jam-analog',
    ),
    DemoBarang(
        penjualEmail: 'demo.raka@lagora.com',
        kategori: 'Buku & Hobi',
        nama: 'Paket Buku Kuliah Teknik',
        harga: 190000,
        kondisi: 'Bekas',
        deskripsi: 'Isi paket tiga buku dasar teknik. Beberapa halaman diberi catatan pensil.',
        lokasi: 'Solo',
        slug: 'buku-kuliah',
    ),
    DemoBarang(
        penjualEmail: 'demo.raka@lagora.com',
        kategori: 'Buku & Hobi',
        nama: 'Kalkulator Ilmiah Casio',
        harga: 235000,
        kondisi: 'Seperti Baru',
        deskripsi: 'Kalkulator ilmiah lengkap untuk kuliah. Tombol responsif dan cover masih ada.',
        lokasi: 'Boyolali',
        slug: 'kalkulator-ilmiah',
    ),
    DemoBarang(
        penjualEmail: 'demo.raka@lagora.com',
        kategori: 'Furniture',
        nama: 'Meja Belajar Kayu Compact',
        harga: 650000,
        kondisi: 'Bekas',
        deskripsi: 'Ukuran pas untuk kamar kos, permukaan kokoh, dan laci masih berfungsi.',
        lokasi: 'Solo',
        slug: 'meja-belajar',
    ),
    DemoBarang(
        penjualEmail: 'demo.raka@lagora.com',
        kategori: 'Buku & Hobi',
        nama: 'Kamera Mirrorless',
        harga: 4250000,
        kondisi: 'Bekas',
        deskripsi: 'Kamera mirrorless untuk belajar fotografi. Sensor bersih dan tombol berfungsi.',
        lokasi: 'Klaten',
        slug: 'kamera-mirrorless',
    ),
    DemoBarang(
        penjualEmail: 'demo.raka@lagora.com',
        kategori: 'Musik',
        nama: 'Gitar Akustik Yamaha',
        harga: 850000,
        kondisi: 'Seperti Baru',
        deskripsi: 'Suara tetap jernih, neck lurus, dan senar baru diganti. Cocok untuk latihan.',
        lokasi: 'Solo',
        slug: 'gitar-akustik',
    ),
    DemoBarang(
        penjualEmail: 'demo.nadia@lagora.com',
        kategori: 'Olahraga',
        nama: 'Raket Badminton Carbon',
        harga: 400000,
        kondisi: 'Seperti Baru',
        deskripsi: 'Raket ringan dengan frame utuh. Grip baru dan siap dipakai bermain.',
        lokasi: 'Sukoharjo',
        slug: 'raket-badminton',
    ),
    DemoBarang(
        penjualEmail: 'demo.nadia@lagora.com',
        kategori: 'Furniture',
        nama: 'Kursi Kerja Ergonomis',
        harga: 790000,
        kondisi: 'Bekas',
        deskripsi: 'Tinggi kursi dapat diatur dan sandaran masih kokoh. Cocok untuk meja kerja.',
        lokasi: 'Karanganyar',
        slug: 'kursi-kerja',
    ),
    DemoBarang(
        penjualEmail: 'demo.nadia@lagora.com',
        kategori: 'Rumah & Dapur',
        nama: 'Lampu Meja LED',
        harga: 125000,
        kondisi: 'Baru',
        deskripsi: 'Lampu LED hemat daya dengan leher fleksibel. Belum pernah dipakai.',
        lokasi: 'Sukoharjo',
        slug: 'lampu-meja',
    ),
    DemoBarang(
        penjualEmail: 'demo.nadia@lagora.com',
        kategori: 'Furniture',
        nama: 'Meja Makan Kayu 4 Kursi',
        harga: 1850000,
        kondisi: 'Bekas',
        deskripsi: 'Satu set meja makan kayu dan empat kursi. Konstruksi stabil, ada bekas pakai ringan.',
        lokasi: 'Sragen',
        slug: 'meja-makan',
    ),
    DemoBarang(
        penjualEmail: 'demo.nadia@lagora.com',
        kategori: 'Otomotif',
        nama: 'Helm Motor Full Face',
        harga: 450000,
        kondisi: 'Seperti Baru',
        deskripsi: 'Visor bening tanpa retak, busa dalam bersih, ukuran M.',
        lokasi: 'Karanganyar',
        slug: 'helm-motor',
    ),
    DemoBarang(
        penjualEmail: 'demo.nadia@lagora.com',
        kategori: 'Otomotif',
        nama: 'Motor Sport 150cc Tahun 2019',
        harga: 13500000,
        kondisi: 'Bekas',
        deskripsi: 'Mesin halus dan surat kendaraan lengkap. Silakan cek unit langsung di lokasi.',
        lokasi: 'Sukoharjo',
        slug: 'motor-bekas',
    ),
    DemoBarang(
        penjualEmail: 'demo.nadia@lagora.com',
        kategori: 'Bayi & Anak',
        nama: 'Stroller Bayi Lipat',
        harga: 850000,
        kondisi: 'Seperti Baru',
        deskripsi: 'Rangka ringan, roda lancar, dan bisa dilipat untuk masuk bagasi mobil.',
        lokasi: 'Wonogiri',
        slug: 'stroller',
    ),
    DemoBarang(
        penjualEmail: 'demo.nadia@lagora.com',
        kategori: 'Kecantikan',
        nama: 'Hair Dryer Ionic',
        harga: 220000,
        kondisi: 'Baru',
        deskripsi: 'Pengering rambut dengan dua pengaturan panas dan kepala diffuser.',
        lokasi: 'Karanganyar',
        slug: 'hairdryer',
    ),
    DemoBarang(
        penjualEmail: 'demo.nadia@lagora.com',
        kategori: 'Hewan Peliharaan',
        nama: 'Paket Mainan Kucing',
        harga: 95000,
        kondisi: 'Baru',
        deskripsi: 'Isi paket bola dan mainan interaktif untuk kucing rumahan. Barang masih baru.',
        lokasi: 'Sukoharjo',
        slug: 'mainan-kucing',
    ),
    DemoBarang(
        penjualEmail: 'demo.nadia@lagora.com',
        kategori: 'Tanaman',
        nama: 'Monstera Deliciosa',
        harga: 120000,
        kondisi: 'Seperti Baru',
        deskripsi: 'Tanaman sehat dengan daun utuh. Sudah termasuk pot plastik dan media tanam.',
        lokasi: 'Sragen',
        slug: 'monstera',
    ),
    DemoBarang(
        penjualEmail: 'demo.nadia@lagora.com',
        kategori: 'Koleksi & Antik',
        nama: 'Radio Vintage AM/FM',
        harga: 320000,
        kondisi: 'Bekas',
        deskripsi: 'Radio koleksi bergaya klasik. Tuner AM/FM berfungsi dan bodi terawat.',
        lokasi: 'Karanganyar',
        slug: 'radio-vintage',
    ),
    DemoBarang(
        penjualEmail: 'demo.nadia@lagora.com',
        kategori: 'Kantor',
        nama: 'Organizer Meja dan Alat Tulis',
        harga: 65000,
        kondisi: 'Baru',
        deskripsi: 'Tempat alat tulis dengan beberapa kompartemen. Membantu meja tetap rapi.',
        lokasi: 'Sukoharjo',
        slug: 'organizer',
    ),
    DemoBarang(
        penjualEmail: 'demo.nadia@lagora.com',
        kategori: 'Lainnya',
        nama: 'Tumbler Stainless 600 ml',
        harga: 85000,
        kondisi: 'Baru',
        deskripsi: 'Botol minum stainless dengan tutup rapat dan kapasitas 600 ml.',
        lokasi: 'Sragen',
        slug: 'tumbler',
    ),
];

const demoBarangTerjual = [
    DemoBarang(
        penjualEmail: 'demo.raka@lagora.com',
        kategori: 'Elektronik',
        nama: 'Tablet 10 Inci untuk Belajar',
        harga: 2450000,
        kondisi: 'Seperti Baru',
        deskripsi: 'Tablet ringan untuk membaca dan kelas daring. Sudah laku melalui transaksi COD.',
        lokasi: 'Solo',
        slug: 'tablet-terjual',
    ),
    DemoBarang(
        penjualEmail: 'demo.raka@lagora.com',
        kategori: 'Elektronik',
        nama: 'Mouse Wireless Silent',
        harga: 120000,
        kondisi: 'Seperti Baru',
        deskripsi: 'Mouse senyap dengan dongle USB. Sudah terjual dan menjadi bagian dari riwayat toko.',
        lokasi: 'Klaten',
        slug: 'mouse-terjual',
    ),
    DemoBarang(
        penjualEmail: 'demo.nadia@lagora.com',
        kategori: 'Olahraga',
        nama: 'Sepeda Gunung 27.5 Inci',
        harga: 1850000,
        kondisi: 'Bekas',
        deskripsi: 'Sepeda gunung dengan rem dan perpindahan gigi normal. Sudah terjual melalui COD.',
        lokasi: 'Karanganyar',
        slug: 'sepeda-terjual',
    ),
    DemoBarang(
        penjualEmail: 'demo.nadia@lagora.com',
        kategori: 'Elektronik',
        nama: 'Speaker Bluetooth Portable',
        harga: 275000,
        kondisi: 'Seperti Baru',
        deskripsi: 'Speaker portable dengan baterai yang masih awet. Sudah laku melalui transaksi COD.',
        lokasi: 'Sukoharjo',
        slug: 'speaker-terjual',
    ),
];

const semuaDemoBarang = [...demoBarang, ...demoBarangTerjual];

const demoRiwayatPesanan = [
    DemoRiwayatPesanan(
        penjualEmail: 'demo.raka@lagora.com',
        pembeliEmail: 'demo.pembeli@lagora.com',
        slugBarang: 'tablet-terjual',
        hargaSepakat: 2450000,
        lokasiCod: 'Solo - Manahan',
        jadwalCod: '12 Oktober 2026, 10.00',
        tanggal: '10 Oktober 2026',
        rating: 5,
        komentar: 'Tablet sesuai foto dan penjual menjelaskan kondisinya dengan jujur. COD lancar.',
        balasan: 'Terima kasih sudah bertransaksi. Semoga tabletnya bermanfaat.',
    ),
    DemoRiwayatPesanan(
        penjualEmail: 'demo.raka@lagora.com',
        pembeliEmail: 'demo.dewi@lagora.com',
        slugBarang: 'mouse-terjual',
        hargaSepakat: 120000,
        lokasiCod: 'Klaten - Alun-Alun',
        jadwalCod: '18 November 2026, 15.30',
        tanggal: '16 November 2026',
        rating: 4,
        komentar: 'Barang berfungsi baik dan janjian COD tepat waktu. Terima kasih.',
        balasan: 'Terima kasih, Kak Dewi. Senang barangnya cocok.',
    ),
    DemoRiwayatPesanan(
        penjualEmail: 'demo.nadia@lagora.com',
        pembeliEmail: 'demo.bima@lagora.com',
        slugBarang: 'sepeda-terjual',
        hargaSepakat: 1850000,
        lokasiCod: 'Karanganyar - Alun-Alun',
        jadwalCod: '22 November 2026, 09.00',
        tanggal: '20 November 2026',
        rating: 5,
        komentar: 'Sepeda bisa dicoba sebelum transaksi dan kondisinya sesuai keterangan.',
        balasan: 'Terima kasih, Mas Bima. Selamat bersepeda!',
    ),
    DemoRiwayatPesanan(
        penjualEmail: 'demo.nadia@lagora.com',
        pembeliEmail: 'demo.pembeli@lagora.com',
        slugBarang: 'speaker-terjual',
        hargaSepakat: 275000,
        lokasiCod: 'Sukoharjo - The Park',
        jadwalCod: '5 Desember 2026, 13.00',
        tanggal: '3 Desember 2026',
        rating: 5,
        komentar: 'Speaker bersih, suaranya bagus, dan penjual responsif saat janjian.',
        balasan: 'Terima kasih atas ulasannya. Semoga speakernya awet dipakai.',
    ),
];
