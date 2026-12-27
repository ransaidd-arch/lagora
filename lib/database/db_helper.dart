import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'demo_data.dart';

class DbHelper {
    DbHelper._();
    static final DbHelper instance = DbHelper._();

    Future<Database>? _db;

    Future<Database> get database => _db ??= _open();

    static String hashPassword(String password) =>
        sha256.convert(utf8.encode(password)).toString();

    Future<Database> _open() async {
        final path = join(await getDatabasesPath(), 'lagora.db');
        return openDatabase(
            path,
            version: 8,
            onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
            onCreate: _create,
            onUpgrade: _upgrade,
        );
    }

    Future<void> _upgrade(Database db, int oldVersion, int newVersion) async {
        if (oldVersion < 2) {
            await db.execute('ALTER TABLE ulasan ADD COLUMN balasan TEXT');
        }
        if (oldVersion < 3) {
            await db.execute(
                "ALTER TABLE barang ADD COLUMN lokasi TEXT NOT NULL DEFAULT 'Solo'",
            );
        }
        if (oldVersion < 4) {
            await db.execute('ALTER TABLE users ADD COLUMN id_card_path TEXT');
        }
        if (oldVersion < 5) {
            await db.execute("ALTER TABLE users ADD COLUMN is_admin INTEGER NOT NULL DEFAULT 0");
            await db.execute("ALTER TABLE users ADD COLUMN status_verifikasi TEXT NOT NULL DEFAULT 'disetujui'");
            await db.insert('users', {
                'nama': 'Admin Lagora',
                'email': 'admin@lagora.com',
                'password': hashPassword('admin123'),
                'no_wa': '6280000000000',
                'role': 'penjual',
                'is_admin': 1,
                'status_verifikasi': 'disetujui',
            });
        }
        if (oldVersion < 6) {
            for (final nama in _namaKategori) {
                await db.insert(
                    'kategori',
                    {'nama': nama},
                    conflictAlgorithm: ConflictAlgorithm.ignore,
                );
            }
        }
        if (oldVersion < 7) {
            await _seedDemo(db);
        }
        if (oldVersion < 8) {
            await _seedDemo(db);
            await _seedDemoRiwayat(db);
        }
    }

    Future<void> _create(Database db, int version) async {
        await db.execute('''
            CREATE TABLE users (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                nama TEXT NOT NULL,
                email TEXT NOT NULL,
                password TEXT NOT NULL,
                no_wa TEXT NOT NULL,
                role TEXT NOT NULL CHECK (role IN ('penjual', 'pembeli')),
                id_card_path TEXT,
                is_admin INTEGER NOT NULL DEFAULT 0,
                status_verifikasi TEXT NOT NULL DEFAULT 'disetujui'
                    CHECK (status_verifikasi IN ('menunggu', 'disetujui', 'ditolak')),
                UNIQUE (email, role)
            )
        ''');
        await db.execute('''
            CREATE TABLE kategori (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                nama TEXT NOT NULL UNIQUE
            )
        ''');
        await db.execute('''
            CREATE TABLE barang (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                penjual_id INTEGER NOT NULL REFERENCES users(id),
                kategori_id INTEGER NOT NULL REFERENCES kategori(id),
                nama TEXT NOT NULL,
                harga INTEGER NOT NULL CHECK (harga > 0),
                kondisi TEXT NOT NULL,
                deskripsi TEXT NOT NULL,
                lokasi TEXT NOT NULL DEFAULT 'Solo',
                foto_path TEXT
            )
        ''');
        await db.execute('''
            CREATE TABLE pesanan (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                pembeli_id INTEGER NOT NULL REFERENCES users(id),
                barang_id INTEGER NOT NULL REFERENCES barang(id),
                harga_sepakat INTEGER NOT NULL CHECK (harga_sepakat > 0),
                lokasi_cod TEXT NOT NULL,
                jadwal_cod TEXT NOT NULL,
                tanggal TEXT NOT NULL,
                status TEXT NOT NULL DEFAULT 'dipesan'
                    CHECK (status IN ('dipesan', 'dikonfirmasi', 'selesai', 'ditolak')),
                bukti_path TEXT
            )
        ''');
        await db.execute('''
            CREATE TABLE ulasan (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                pesanan_id INTEGER NOT NULL UNIQUE REFERENCES pesanan(id),
                rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
                komentar TEXT NOT NULL,
                balasan TEXT
            )
        ''');

        await db.insert('users', {
            'nama': 'Toko Lagora',
            'email': 'penjual@lagora.com',
            'password': hashPassword('penjual123'),
            'no_wa': '6281234567890',
            'role': 'penjual',
        });
        await db.insert('users', {
            'nama': 'Admin Lagora',
            'email': 'admin@lagora.com',
            'password': hashPassword('admin123'),
            'no_wa': '6280000000000',
            'role': 'penjual',
            'is_admin': 1,
            'status_verifikasi': 'disetujui',
        });
        for (final nama in _namaKategori) {
            await db.insert('kategori', {'nama': nama});
        }
        await _seedDemo(db);
        await _seedDemoRiwayat(db);
    }

    Future<void> _seedDemo(Database db) async {
        for (final pembeli in [demoPembeli, ...demoPelangganTambahan]) {
            await db.insert(
                'users',
                {
                    'nama': pembeli.nama,
                    'email': pembeli.email,
                    'password': hashPassword(pembeli.password),
                    'no_wa': pembeli.noWa,
                    'role': 'pembeli',
                    'is_admin': 0,
                    'status_verifikasi': 'disetujui',
                },
                conflictAlgorithm: ConflictAlgorithm.ignore,
            );
        }

        final penjualId = <String, int>{};
        for (final penjual in demoPenjual) {
            await db.insert(
                'users',
                {
                    'nama': penjual.nama,
                    'email': penjual.email,
                    'password': hashPassword(penjual.password),
                    'no_wa': penjual.noWa,
                    'role': 'penjual',
                    'is_admin': 0,
                    'status_verifikasi': 'disetujui',
                },
                conflictAlgorithm: ConflictAlgorithm.ignore,
            );
            final hasil = await db.query(
                'users',
                columns: ['id'],
                where: 'email = ? AND role = ?',
                whereArgs: [penjual.email, 'penjual'],
                limit: 1,
            );
            if (hasil.isNotEmpty) penjualId[penjual.email] = hasil.first['id'] as int;
        }

        final kategori = await db.query('kategori', columns: ['id', 'nama']);
        final kategoriId = {
            for (final item in kategori) '${item['nama']}': item['id'] as int,
        };

        for (final barang in semuaDemoBarang) {
            final sellerId = penjualId[barang.penjualEmail];
            final catId = kategoriId[barang.kategori];
            if (sellerId == null || catId == null) continue;

            final sudahAda = await db.query(
                'barang',
                columns: ['id'],
                where: 'penjual_id = ? AND nama = ?',
                whereArgs: [sellerId, barang.nama],
                limit: 1,
            );
            if (sudahAda.isNotEmpty) continue;

            await db.insert('barang', {
                'penjual_id': sellerId,
                'kategori_id': catId,
                'nama': barang.nama,
                'harga': barang.harga,
                'kondisi': barang.kondisi,
                'deskripsi': barang.deskripsi,
                'lokasi': barang.lokasi,
                'foto_path': barang.fotoPath,
            });
        }
    }

    Future<void> _seedDemoRiwayat(Database db) async {
        final akun = await db.query('users', columns: ['id', 'email']);
        final akunId = {
            for (final item in akun) '${item['email']}': item['id'] as int,
        };
        final penjualId = {
            for (final penjual in demoPenjual)
                penjual.email: akunId[penjual.email],
        };

        for (final riwayat in demoRiwayatPesanan) {
            final sellerId = penjualId[riwayat.penjualEmail];
            final buyerId = akunId[riwayat.pembeliEmail];
            DemoBarang? produk;
            for (final barang in semuaDemoBarang) {
                if (barang.slug == riwayat.slugBarang) {
                    produk = barang;
                    break;
                }
            }
            if (sellerId == null || buyerId == null || produk == null) continue;

            final barangAda = await db.query(
                'barang',
                columns: ['id'],
                where: 'penjual_id = ? AND nama = ?',
                whereArgs: [sellerId, produk.nama],
                limit: 1,
            );
            if (barangAda.isEmpty) continue;
            final barangId = barangAda.first['id'] as int;

            final pesananAda = await db.query(
                'pesanan',
                columns: ['id'],
                where: 'pembeli_id = ? AND barang_id = ?',
                whereArgs: [buyerId, barangId],
                limit: 1,
            );
            final pesananId = pesananAda.isNotEmpty
                ? pesananAda.first['id'] as int
                : await db.insert('pesanan', {
                    'pembeli_id': buyerId,
                    'barang_id': barangId,
                    'harga_sepakat': riwayat.hargaSepakat,
                    'lokasi_cod': riwayat.lokasiCod,
                    'jadwal_cod': riwayat.jadwalCod,
                    'tanggal': riwayat.tanggal,
                    'status': 'selesai',
                });

            final ulasanAda = await db.query(
                'ulasan',
                columns: ['id'],
                where: 'pesanan_id = ?',
                whereArgs: [pesananId],
                limit: 1,
            );
            if (ulasanAda.isEmpty) {
                await db.insert('ulasan', {
                    'pesanan_id': pesananId,
                    'rating': riwayat.rating,
                    'komentar': riwayat.komentar,
                    'balasan': riwayat.balasan,
                });
            }
        }
    }

    static const _namaKategori = [
        'Elektronik',
        'Fashion',
        'Olahraga',
        'Furniture',
        'Rumah & Dapur',
        'Buku & Hobi',
        'Otomotif',
        'Bayi & Anak',
        'Kecantikan',
        'Hewan Peliharaan',
        'Tanaman',
        'Musik',
        'Kantor',
        'Koleksi & Antik',
        'Lainnya',
    ];
}
