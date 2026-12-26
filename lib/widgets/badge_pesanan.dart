import 'package:flutter/material.dart';

import '../theme.dart';

class BadgePesanan extends StatelessWidget {
    const BadgePesanan({super.key, required this.status});

    final String status;

    @override
    Widget build(BuildContext context) {
        final String teks;
        final Color latar;
        final Color warna;
        IconData? ikon;
        switch (status) {
            case 'selesai':
                teks = 'Selesai';
                latar = hijauTua;
                warna = Colors.white;
                ikon = Icons.check_circle_outline;
            case 'dikonfirmasi':
                teks = 'Dikonfirmasi';
                latar = hijauMuda;
                warna = teksUtama;
            case 'ditolak':
                teks = 'Ditolak';
                latar = const Color(0xFFFBE9E7);
                warna = const Color(0xFF9B2C2C);
            default:
                teks = 'Dipesan';
                latar = const Color(0xFFFFE9B5);
                warna = const Color(0xFF5C4400);
        }
        return Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
                color: latar,
                borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                    if (ikon != null) ...[
                        Icon(ikon, size: 14, color: warna),
                        const SizedBox(width: 4),
                    ],
                    Text(
                        teks,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: warna),
                    ),
                ],
            ),
        );
    }
}
