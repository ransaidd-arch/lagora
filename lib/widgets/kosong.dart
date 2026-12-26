import 'package:flutter/material.dart';

import '../theme.dart';

class Kosong extends StatelessWidget {
    const Kosong({
        super.key,
        required this.ikon,
        required this.judul,
        required this.teks,
        this.tombol,
        this.onTombol,
    });

    final IconData ikon;
    final String judul;
    final String teks;
    final String? tombol;
    final VoidCallback? onTombol;

    @override
    Widget build(BuildContext context) {
        return Center(
            child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                        CircleAvatar(
                            radius: 40,
                            backgroundColor: const Color(0xFFEFF2EC),
                            child: Icon(ikon, size: 36, color: teksRedup),
                        ),
                        const SizedBox(height: 24),
                        Text(
                            judul,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                            teks,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: teksRedup),
                        ),
                        if (tombol != null) ...[
                            const SizedBox(height: 24),
                            FilledButton.icon(
                                onPressed: onTombol,
                                icon: const Icon(Icons.refresh),
                                label: Text(tombol!),
                            ),
                        ],
                    ],
                ),
            ),
        );
    }
}
