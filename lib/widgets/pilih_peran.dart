import 'package:flutter/material.dart';

import '../theme.dart';

class PilihPeran extends StatelessWidget {
    const PilihPeran({super.key, required this.role, required this.onChanged, this.termasukAdmin = false});

    final String role;
    final ValueChanged<String> onChanged;
    final bool termasukAdmin;

    Widget _pilihan(String nilai, String teks) {
        final aktif = role == nilai;
        return Expanded(
            child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => onChanged(nilai),
                child: Container(
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        color: aktif ? hijauMuda : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: aktif ? null : Border.all(color: garis),
                    ),
                    child: Text(
                        teks,
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: aktif ? teksUtama : teksRedup,
                        ),
                    ),
                ),
            ),
        );
    }

    @override
    Widget build(BuildContext context) {
        return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
                const Text('Pilih peran', style: TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                Row(children: [
                    _pilihan('pembeli', 'Pembeli'),
                    const SizedBox(width: 8),
                    _pilihan('penjual', 'Penjual'),
                    if (termasukAdmin) ...[
                        const SizedBox(width: 8),
                        _pilihan('admin', 'Admin'),
                    ],
                ]),
            ],
        );
    }
}
