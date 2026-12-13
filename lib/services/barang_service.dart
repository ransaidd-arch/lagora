import 'package:sqflite/sqflite.dart';

import '../database/db_helper.dart';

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
  }) async {
    final db = await DbHelper.instance.database;
    return db.query(
      'barang',
      where: 'nama LIKE ?${kategoriId == null ? '' : ' AND kategori_id = ?'}',
      whereArgs: ['%$cari%', ?kategoriId],
      orderBy: 'id DESC',
    );
  }

  static Future<void> simpan(Map<String, Object?> data, int? id) async {
    final db = await DbHelper.instance.database;
    if (id == null) {
      await db.insert('barang', data);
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