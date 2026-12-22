import '../database/db_helper.dart';

class RingkasanService {
    static Future<Map<String, int>> hitung(int penjualId) async {
        final db = await DbHelper.instance.database;
        final barang = await db.rawQuery(
            'SELECT COUNT(*) AS total FROM barang WHERE penjual_id = ?',
            [penjualId],
        );
        final pesanan = await db.rawQuery('''
            SELECT p.status, COUNT(*) AS total
            FROM pesanan p
            JOIN barang b ON b.id = p.barang_id
            WHERE b.penjual_id = ?
            GROUP BY p.status
        ''', [penjualId]);

        final hasil = {
            'barang': barang.first['total'] as int,
            'dipesan': 0,
            'dikonfirmasi': 0,
            'selesai': 0,
            'ditolak': 0,
        };
        for (final baris in pesanan) {
            hasil['${baris['status']}'] = baris['total'] as int;
        }
        return hasil;
    }
}
