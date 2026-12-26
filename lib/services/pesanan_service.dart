import '../database/db_helper.dart';

class PesananService {
    static const _query = '''
        SELECT p.*, b.nama AS barang, b.foto_path, u.nama AS pembeli, u.no_wa,
            s.nama AS penjual,
            (SELECT id FROM ulasan WHERE pesanan_id = p.id) AS ulasan_id
        FROM pesanan p
        JOIN barang b ON b.id = p.barang_id
        JOIN users u ON u.id = p.pembeli_id
        JOIN users s ON s.id = b.penjual_id
    ''';

    static Future<String> waPenjual(int penjualId) async {
        final db = await DbHelper.instance.database;
        final hasil = await db.query('users', where: 'id = ?', whereArgs: [penjualId]);
        return hasil.first['no_wa'] as String;
    }

    static Future<bool> buat(Map<String, Object?> data) async {
        final db = await DbHelper.instance.database;
        return db.transaction((txn) async {
            final ada = await txn.query(
                'pesanan',
                where: "barang_id = ? AND status != 'ditolak'",
                whereArgs: [data['barang_id']],
            );
            if (ada.isNotEmpty) return false;
            await txn.insert('pesanan', data);
            return true;
        });
    }

    static Future<List<Map<String, Object?>>> daftar(int userId, bool penjual) async {
        final db = await DbHelper.instance.database;
        final kolom = penjual ? 'b.penjual_id' : 'p.pembeli_id';
        return db.rawQuery('$_query WHERE $kolom = ? ORDER BY p.id DESC', [userId]);
    }

    static Future<Map<String, Object?>> detail(int id) async {
        final db = await DbHelper.instance.database;
        final hasil = await db.rawQuery('$_query WHERE p.id = ?', [id]);
        return hasil.first;
    }

    static Future<void> ubahStatus(int id, String dari, String ke) async {
        final db = await DbHelper.instance.database;
        await db.update(
            'pesanan',
            {'status': ke},
            where: 'id = ? AND status = ?',
            whereArgs: [id, dari],
        );
    }

    static Future<void> simpanBukti(int id, String path) async {
        final db = await DbHelper.instance.database;
        await db.update(
            'pesanan',
            {'bukti_path': path},
            where: "id = ? AND status = 'dikonfirmasi'",
            whereArgs: [id],
        );
    }
}
