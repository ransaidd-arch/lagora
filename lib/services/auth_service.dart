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
        final hasil = await db.query(
            'users',
            where: 'email = ? AND password = ? AND role = ?',
            whereArgs: [
                email.trim().toLowerCase(),
                DbHelper.hashPassword(password),
                role,
            ],
        );
        if (hasil.isEmpty) return null;

        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt(_key, hasil.first['id'] as int);
        return hasil.first;
    }

    static Future<bool> register(
        String nama,
        String email,
        String noWa,
        String password,
        String role,
        ) async {
        final db = await DbHelper.instance.database;
        try {
            await db.insert('users', {
                'nama': nama.trim(),
                'email': email.trim().toLowerCase(),
                'no_wa': noWa.trim(),
                'password': DbHelper.hashPassword(password),
                'role': role,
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
        return hasil.isEmpty ? null : hasil.first;
    }

    static Future<bool> ubahProfil(int id, String nama, String email, String noWa) async {
        final db = await DbHelper.instance.database;
        try {
            await db.update(
                'users',
                {'nama': nama.trim(), 'email': email.trim().toLowerCase(), 'no_wa': noWa.trim()},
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