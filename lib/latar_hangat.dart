import 'dart:math';
import 'package:flutter/material.dart';
import 'app_colors.dart';

// Latar gradasi persik ke jingga dengan garis lengkung tipis, seperti hawa panas
// dari bara. Dipakai splash, Masuk, dan Daftar
class LatarHangat extends StatelessWidget {
  const LatarHangat({super.key});

  @override
  Widget build(BuildContext context) => const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.persik, Color(0xFFFFCDAE), Color(0xFFFFAE84)],
          ),
        ),
        child: CustomPaint(painter: _GarisLengkung(), child: SizedBox.expand()),
      );
}

class _GarisLengkung extends CustomPainter {
  const _GarisLengkung();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final garis = Paint()
      ..color = Colors.white.withValues(alpha: 0.38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    // Garis berjarak makin renggang, bergelombang searah
    for (var i = 0; i < 16; i++) {
      final path = Path();
      for (var x = -10.0; x <= size.width + 10; x += 8) {
        final y = -40 +
            i * 15 +
            i * i * 0.9 +
            sin(x / size.width * pi * 1.6 + i * 0.13) * (26 + i * 2.2) +
            x * 0.12;
        x < 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      canvas.drawPath(path, garis);
    }
  }

  @override
  bool shouldRepaint(_GarisLengkung lama) => false;
}
