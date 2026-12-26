import 'package:sqflite/sqflite.dart';

import '../database/db_helper.dart';

class UlasanService {
    static Future<void> tambah(int pesananId, int rating, String komentar) async {
        final db = await DbHelper.instance.database;
        await db.insert(
            'ulasan',
            {'pesanan_id': pesananId, 'rating': rating, 'komentar': komentar},
            conflictAlgorithm: ConflictAlgorithm.ignore,
        );
    }

    static Future<void> ubah(int id, int rating, String komentar) async {
        final db = await DbHelper.instance.database;
        await db.update(
            'ulasan',
            {'rating': rating, 'komentar': komentar},
            where: 'id = ?',
            whereArgs: [id],
        );
    }

    static Future<void> balas(int id, String balasan) async {
        final db = await DbHelper.instance.database;
        await db.update(
            'ulasan',
            {'balasan': balasan},
            where: 'id = ?',
            whereArgs: [id],
        );
    }

    static Future<void> hapusBalasan(int id) async {
        final db = await DbHelper.instance.database;
        await db.update(
            'ulasan',
            {'balasan': null},
            where: 'id = ?',
            whereArgs: [id],
        );
    }

    static Future<void> hapus(int id) async {
        final db = await DbHelper.instance.database;
        await db.delete('ulasan', where: 'id = ?', whereArgs: [id]);
    }

    static Future<Map<String, Object?>?> dariPesanan(int pesananId) async {
        final db = await DbHelper.instance.database;
        final hasil = await db.query(
            'ulasan',
            where: 'pesanan_id = ?',
            whereArgs: [pesananId],
        );
        return hasil.isEmpty ? null : hasil.first;
    }

    static Future<List<Map<String, Object?>>> untukPenjual(int penjualId) async {
        final db = await DbHelper.instance.database;
        return db.rawQuery('''
            SELECT l.*, u.nama AS pembeli, b.nama AS barang, p.pembeli_id
            FROM ulasan l
            JOIN pesanan p ON p.id = l.pesanan_id
            JOIN barang b ON b.id = p.barang_id
            JOIN users u ON u.id = p.pembeli_id
            WHERE b.penjual_id = ?
            ORDER BY l.id DESC
        ''', [penjualId]);
    }

    static Future<Map<String, Object?>> info(int penjualId) async {
        final db = await DbHelper.instance.database;
        const dasar = '''
            FROM ulasan l
            JOIN pesanan p ON p.id = l.pesanan_id
            JOIN barang b ON b.id = p.barang_id
            WHERE b.penjual_id = u.id
        ''';
        final hasil = await db.rawQuery('''
            SELECT u.nama,
                (SELECT AVG(l.rating) $dasar) AS rata,
                (SELECT COUNT(*) $dasar) AS jumlah
            FROM users u
            WHERE u.id = ?
        ''', [penjualId]);
        return hasil.first;
    }
}