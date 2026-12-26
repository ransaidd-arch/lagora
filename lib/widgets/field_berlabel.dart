import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

String beriTitik(String teks) => teks
    .replaceAll(RegExp(r'\D'), '')
    .replaceAll(RegExp(r'\B(?=(\d{3})+(?!\d))'), '.');

class FormatRibuan extends TextInputFormatter {
    @override
    TextEditingValue formatEditUpdate(TextEditingValue lama, TextEditingValue baru) {
        final teks = beriTitik(baru.text);
        return TextEditingValue(text: teks, selection: TextSelection.collapsed(offset: teks.length));
    }
}

class FieldBerlabel extends StatefulWidget {
    const FieldBerlabel({
        super.key,
        required this.label,
        required this.controller,
        required this.hint,
        required this.validator,
        this.keyboard,
        this.format,
        this.rahasia = false,
        this.bantuan,
        this.baris = 1,
    });

    final String label;
    final TextEditingController controller;
    final String hint;
    final String? Function(String) validator;
    final TextInputType? keyboard;
    final List<TextInputFormatter>? format;
    final bool rahasia;
    final String? bantuan;
    final int baris;

    @override
    State<FieldBerlabel> createState() => _FieldBerlabelState();
}

class _FieldBerlabelState extends State<FieldBerlabel> {
    late bool _sembunyi = widget.rahasia;

    @override
    Widget build(BuildContext context) {
        return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
                Text(widget.label, style: const TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                TextFormField(
                    controller: widget.controller,
                    keyboardType: widget.keyboard,
                    inputFormatters: widget.format,
                    obscureText: _sembunyi,
                    maxLines: widget.rahasia ? 1 : widget.baris,
                    decoration: InputDecoration(
                        hintText: widget.hint,
                        helperText: widget.bantuan,
                        helperMaxLines: 2,
                        suffixIcon: widget.rahasia
                            ? IconButton(
                            onPressed: () => setState(() => _sembunyi = !_sembunyi),
                            icon: Icon(
                                _sembunyi ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                            ),
                        )
                            : null,
                    ),
                    validator: (v) => widget.validator(v!.trim()),
                ),
            ],
        );
    }
}