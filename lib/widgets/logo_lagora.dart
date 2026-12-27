import 'package:flutter/material.dart';

import '../theme.dart';

class LogoLagora extends StatelessWidget {
    const LogoLagora({super.key, this.ukuran = 21, this.warna});

    final double ukuran;
    final Color? warna;

    @override
    Widget build(BuildContext context) {
        return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
                Icon(Icons.eco_outlined, size: ukuran + 1, color: warna ?? hijauTua),
                const SizedBox(width: 6),
                Text(
                    'lagora',
                    style: TextStyle(
                        fontSize: ukuran,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.5,
                        color: warna ?? const Color(0xFF002915),
                    ),
                ),
            ],
        );
    }
}
