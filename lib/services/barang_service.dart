import 'package:sqflite/sqflite.dart';

import '../database/db_helper.dart';
import 'auth_service.dart';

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
        bool hanyaTersedia = false,
    }) async {
        final db = await DbHelper.instance.database;
        var filter = 'nama LIKE ?';
        if (kategoriId != null) filter += ' AND kategori_id = ?';
        if (hanyaTersedia) {
            filter += " AND id NOT IN "
                "(SELECT barang_id FROM pesanan WHERE status != 'ditolak')";
        }
        final user = await AuthService.currentUser();
        if (!hanyaTersedia) filter += ' AND penjual_id = ?';
        return db.query(
            'barang',
            columns: [
                '*',
                "(SELECT status FROM pesanan WHERE barang_id = barang.id "
                    "AND status != 'ditolak') AS status_pesanan",
            ],
            where: filter,
            whereArgs: ['%$cari%', ?kategoriId, if (!hanyaTersedia) user!['id']],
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