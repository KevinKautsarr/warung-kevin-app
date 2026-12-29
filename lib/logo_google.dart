import 'dart:math';
import 'package:flutter/material.dart';

// Logo G milik Google untuk tombol masuk
class LogoGoogle extends StatelessWidget {
  const LogoGoogle({super.key});

  @override
  Widget build(BuildContext context) =>
      const CustomPaint(size: Size.square(20), painter: _PelukisG());
}

class _PelukisG extends CustomPainter {
  const _PelukisG();

  @override
  void paint(Canvas kanvas, Size ukuran) {
    final tebal = ukuran.width * 0.2;
    final kotak = (Offset.zero & ukuran).deflate(tebal / 2);
    void busur(double mulai, double sapuan, Color warna) => kanvas.drawArc(
          kotak,
          mulai * pi / 180,
          sapuan * pi / 180,
          false,
          Paint()
            ..color = warna
            ..style = PaintingStyle.stroke
            ..strokeWidth = tebal,
        );
    busur(0, 48, const Color(0xFF4285F4));
    busur(45, 105, const Color(0xFF34A853));
    busur(150, 58, const Color(0xFFFBBC05));
    busur(208, 110, const Color(0xFFEA4335));
    // Garis mendatar di tengah huruf G
    kanvas.drawRect(
      Rect.fromLTWH(ukuran.width / 2, (ukuran.height - tebal) / 2, ukuran.width / 2, tebal),
      Paint()..color = const Color(0xFF4285F4),
    );
  }

  @override
  bool shouldRepaint(_PelukisG lama) => false;
}
