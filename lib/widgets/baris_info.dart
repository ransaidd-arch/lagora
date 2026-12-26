import 'package:flutter/material.dart';

import '../theme.dart';

class BarisInfo extends StatelessWidget {
    const BarisInfo({super.key, required this.ikon, required this.label, required this.nilai});

    final IconData ikon;
    final String label;
    final String nilai;

    @override
    Widget build(BuildContext context) {
        return Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                    Icon(ikon, size: 17, color: hijauTua),
                    const SizedBox(width: 6),
                    Expanded(
                        child: Text.rich(
                            TextSpan(
                                text: '$label: ',
                                style: const TextStyle(fontSize: 13, color: teksRedup),
                                children: [
                                    TextSpan(
                                        text: nilai,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            color: teksUtama,
                                        ),
                                    ),
                                ],
                            ),
                        ),
                    ),
                ],
            ),
        );
    }
}
