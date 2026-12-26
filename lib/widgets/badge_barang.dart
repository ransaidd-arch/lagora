import 'package:flutter/material.dart';

import '../theme.dart';

class BadgeBarang extends StatelessWidget {
    const BadgeBarang({super.key, this.status});

    final String? status;

    @override
    Widget build(BuildContext context) {
        final String teks;
        final Color latar;
        final Color warna;
        if (status == null) {
            teks = 'Tersedia';
            latar = hijauMuda;
            warna = teksUtama;
        } else if (status == 'selesai') {
            teks = 'Terjual';
            latar = const Color(0xFFE6E9E3);
            warna = teksRedup;
        } else {
            teks = 'Dipesan';
            latar = const Color(0xFFFFE9B5);
            warna = const Color(0xFF5C4400);
        }
        return Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
                color: latar,
                borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
                teks,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: warna),
            ),
        );
    }
}
