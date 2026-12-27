import 'package:flutter/material.dart';

import 'gambar_barang.dart';

class LihatFoto extends StatefulWidget {
  const LihatFoto({super.key, required this.foto, required this.awal});

  final List<String> foto;
  final int awal;

  @override
  State<LihatFoto> createState() => _LihatFotoState();
}

class _LihatFotoState extends State<LihatFoto> {
  late final _halaman = PageController(initialPage: widget.awal);
  late int _posisi = widget.awal;
  bool _diperbesar = false;
  late final _kontrol = [for (final _ in widget.foto) TransformationController()];

  @override
  void dispose() {
    for (final k in _kontrol) {
      k.dispose();
    }
    _halaman.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('${_posisi + 1}/${widget.foto.length}'),
      ),
      body: PageView.builder(
        controller: _halaman,
        physics: _diperbesar ? const NeverScrollableScrollPhysics() : null,
        onPageChanged: (i) => setState(() {
          _posisi = i;
          _diperbesar = false;
        }),
        itemCount: widget.foto.length,
        itemBuilder: (_, i) {
          final kontrol = _kontrol[i];
          return InteractiveViewer(
            transformationController: kontrol,
            maxScale: 4,
            onInteractionEnd: (_) => setState(
                  () => _diperbesar = kontrol.value.getMaxScaleOnAxis() > 1.01,
            ),
            child: Center(child: gambarBarang(widget.foto[i], fit: BoxFit.contain)),
          );
        },
      ),
    );
  }
}
