import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../database/db_helper.dart';

class AuthService {
  static const _key = 'user_id';

  static Future<Map<String, Object?>?> login(
    String email,
    String password,
    String role,
  ) async {
    final db = await DbHelper.instance.database;

    final admin = role == 'admin';
    final hasil = await db.query(
      'users',
      where: admin
          ? 'email = ? AND password = ? AND is_admin = 1'
          : 'email = ? AND password = ? AND role = ? AND is_admin = 0',
      whereArgs: admin
          ? [email.trim().toLowerCase(), DbHelper.hashPassword(password)]
          : [email.trim().toLowerCase(), DbHelper.hashPassword(password), role],
    );

    if (hasil.isEmpty) return null;

    final akun = Map<String, Object?>.from(hasil.first);
    if (role == 'penjual' && akun['status_verifikasi'] != 'disetujui') {
      return {'_login_error': akun['status_verifikasi']};
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, akun['id'] as int);

    if (admin) akun['role'] = 'admin';
    return akun;
  }

  static Future<bool> register(
    String nama,
    String email,
    String noWa,
    String password,
    String role, {
    String? idCardPath,
  }) async {
    final db = await DbHelper.instance.database;

    try {
      await db.insert('users', {
        'nama': nama.trim(),
        'email': email.trim().toLowerCase(),
        'no_wa': noWa.trim(),
        'password': DbHelper.hashPassword(password),
        'role': role,
        'id_card_path': idCardPath,
        'status_verifikasi': role == 'penjual' ? 'menunggu' : 'disetujui',
      });

      return true;
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) return false;
      rethrow;
    }
  }

  static Future<Map<String, Object?>?> currentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt(_key);

    if (id == null) return null;

    final db = await DbHelper.instance.database;

    final hasil = await db.query('users', where: 'id = ?', whereArgs: [id]);

    if (hasil.isEmpty) return null;
    final akun = Map<String, Object?>.from(hasil.first);
    if (akun['is_admin'] == 1) akun['role'] = 'admin';
    return akun;
  }

  static Future<List<Map<String, Object?>>> daftarPenjual({String? status}) async {
    final db = await DbHelper.instance.database;
    return db.query(
      'users',
      columns: ['id', 'nama', 'email', 'no_wa', 'id_card_path', 'status_verifikasi'],
      where: status == null
          ? 'role = ? AND is_admin = 0'
          : 'role = ? AND is_admin = 0 AND status_verifikasi = ?',
      whereArgs: status == null ? ['penjual'] : ['penjual', status],
      orderBy: 'id DESC',
    );
  }

  static Future<void> ubahStatusPenjual(int id, String status) async {
    if (!['disetujui', 'ditolak'].contains(status)) {
      throw ArgumentError.value(status, 'status', 'Status verifikasi tidak valid');
    }
    final db = await DbHelper.instance.database;
    await db.update(
      'users',
      {'status_verifikasi': status},
      where: 'id = ? AND role = ? AND is_admin = 0',
      whereArgs: [id, 'penjual'],
    );
  }

  static Future<bool> ubahProfil(
    int id,
    String nama,
    String email,
    String noWa,
  ) async {
    final db = await DbHelper.instance.database;

    try {
      await db.update(
        'users',
        {
          'nama': nama.trim(),
          'email': email.trim().toLowerCase(),
          'no_wa': noWa.trim(),
        },
        where: 'id = ?',
        whereArgs: [id],
      );

      return true;
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) return false;
      rethrow;
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
