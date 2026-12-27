import 'dart:io';

import 'package:flutter/material.dart';

import '../theme.dart';

Widget gambarBarang(
    String path, {
    BoxFit fit = BoxFit.cover,
}) {
    Widget kosong() => const ColoredBox(
        color: Color(0xFFDCEBDD),
        child: Center(child: Icon(Icons.image_outlined, color: teksRedup)),
    );

    Widget gagal(BuildContext context, Object error, StackTrace? stackTrace) => kosong();
    if (path.startsWith('assets/')) {
        return Image.asset(path, fit: fit, errorBuilder: gagal);
    }

    final uri = Uri.tryParse(path);
    if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
        return Image.network(path, fit: fit, errorBuilder: gagal);
    }

    return Image.file(File(path), fit: fit, errorBuilder: gagal);
}
