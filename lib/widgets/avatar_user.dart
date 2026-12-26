import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme.dart';

class AvatarUser extends StatelessWidget {
  const AvatarUser({super.key, required this.userId, required this.nama, this.radius = 20});

  final int userId;
  final String nama;
  final double radius;

  Future<File?> _foto() async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString('foto_profil_$userId');
    if (path == null) return null;
    final file = File(path);
    return await file.exists() ? file : null;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<File?>(
      future: _foto(),
      builder: (context, snapshot) {
        final file = snapshot.data;
        return CircleAvatar(
          radius: radius,
          backgroundColor: hijauMuda,
          backgroundImage: file == null ? null : FileImage(file),
          child: file != null
              ? null
              : Text(
            nama.isEmpty ? '?' : nama[0].toUpperCase(),
            style: const TextStyle(fontWeight: FontWeight.bold, color: hijauTua),
          ),
        );
      },
    );
  }
}