import 'dart:convert';
import 'dart:io';

import 'package:sqflite/sqflite.dart';

import '../database/db_helper.dart';
import 'auth_service.dart';

const daftarLokasi = [
    'Solo',
    'Boyolali',
    'Sukoharjo',
    'Karanganyar',
    'Wonogiri',
    'Sragen',
    'Klaten',
];

/// Muat seluruh kabupaten/kota Indonesia. API ini hanya dipakai saat pembeli
/// membuka pemilih lokasi; daftar lokal tetap tersedia saat offline.
List<String>? _cacheLokasi;

Future<List<String>> muatDaftarLokasi() async {
    if (_cacheLokasi != null) return _cacheLokasi!;
    try {
        final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
        try {
            final request = await client.getUrl(Uri.parse(
                'https://www.emsifa.com/api-wilayah-indonesia/api/provinces.json',
            ));
            final response = await request.close().timeout(const Duration(seconds: 8));
            if (response.statusCode != HttpStatus.ok) return daftarLokasi;
            final provinces = jsonDecode(await response.transform(utf8.decoder).join()) as List;
            final locations = <String>{};
            await Future.wait(provinces.map((province) async {
                try {
                    final req = await client.getUrl(Uri.parse(
                        'https://www.emsifa.com/api-wilayah-indonesia/api/regencies/${province['id']}.json',
                    ));
                    final res = await req.close().timeout(const Duration(seconds: 8));
                    if (res.statusCode != HttpStatus.ok) return;
                    final rows = jsonDecode(await res.transform(utf8.decoder).join()) as List;
                    for (final row in rows) {
                        final name = '${row['name']}'.trim();
                        locations.add(name);
                    }
                } catch (_) {}
            }));
            if (locations.isEmpty) return daftarLokasi;
            locations.addAll(daftarLokasi);
            _cacheLokasi = locations.toList()..sort();
            return _cacheLokasi!;
        } finally {
            client.close(force: true);
        }
    } catch (_) {
        return daftarLokasi;
    }
}

String rupiah(Object? angka) {
    final teks = '$angka'.replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => '.',
    );
    return 'Rp $teks';
}

class BarangService {
    static Future<List<Map<String, Object?>>> kategori() async {
        final db = await DbHelper.instance.database;
        return db.query('kategori');
    }

    static Future<List<Map<String, Object?>>> daftar({
        String cari = '',
        int? kategoriId,
        String? lokasi,
        bool hanyaTersedia = false,
    }) async {
        final db = await DbHelper.instance.database;
        var filter = 'nama LIKE ?';
        if (kategoriId != null) filter += ' AND kategori_id = ?';
        if (lokasi != null) filter += ' AND lokasi = ?';
        if (hanyaTersedia) {
            filter += " AND id NOT IN "
                "(SELECT barang_id FROM pesanan WHERE status != 'ditolak')";
        }
        final user = await AuthService.currentUser();
        if (!hanyaTersedia) filter += ' AND penjual_id = ?';
        final whereArgs = <Object?>['%$cari%'];
        if (kategoriId != null) whereArgs.add(kategoriId);
        if (lokasi != null) whereArgs.add(lokasi);
        if (!hanyaTersedia) whereArgs.add(user?['id']);
        return db.query(
            'barang',
            columns: [
                '*',
                '(SELECT nama FROM kategori WHERE id = barang.kategori_id) AS kategori_nama',
                '(SELECT nama FROM users WHERE id = barang.penjual_id) AS penjual_nama',
                "(SELECT status FROM pesanan WHERE barang_id = barang.id "
                    "AND status != 'ditolak') AS status_pesanan",
            ],
            where: filter,
            whereArgs: whereArgs,
            orderBy: 'id DESC',
        );
    }

    static Future<void> simpan(Map<String, Object?> data, int? id) async {
        final db = await DbHelper.instance.database;
        if (id == null) {
            final user = await AuthService.currentUser();
            await db.insert('barang', {...data, 'penjual_id': user!['id']});
        } else {
            await db.update('barang', data, where: 'id = ?', whereArgs: [id]);
        }
    }

    static Future<bool> hapus(int id) async {
        final db = await DbHelper.instance.database;
        try {
            await db.delete('barang', where: 'id = ?', whereArgs: [id]);
            return true;
        } on DatabaseException {
            return false;
        }
    }
}
