import 'dart:math';

import 'package:flutter/material.dart';

/// Ornamen Islami: pola geometris transparan untuk latar kartu.
class IslamicOrnamentPainter extends CustomPainter {
  final Color warna;
  final double opasitas;

  IslamicOrnamentPainter({required this.warna, this.opasitas = 0.08});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = warna.withValues(alpha: opasitas)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.3;

    // Pola bintang 8 titik (Islamic star pattern)
    for (int i = 0; i < 8; i++) {
      final angle1 = (i * 45) * pi / 180;
      final angle2 = ((i + 2) * 45) * pi / 180;

      final p1 = Offset(
        center.dx + radius * cos(angle1),
        center.dy + radius * sin(angle1),
      );
      final p2 = Offset(
        center.dx + radius * cos(angle2),
        center.dy + radius * sin(angle2),
      );
      canvas.drawLine(p1, p2, paint);
    }

    // Lingkaran luar
    canvas.drawCircle(center, radius, paint);
    canvas.drawCircle(center, radius * 0.6, paint);
    canvas.drawCircle(center, radius * 0.3, paint);
  }

  @override
  bool shouldRepaint(covariant IslamicOrnamentPainter oldDelegate) =>
      oldDelegate.warna != warna || oldDelegate.opasitas != opasitas;
}

/// Widget ornamen yang overlay di atas konten.
class IslamicOrnament extends StatelessWidget {
  final Color warna;
  final double opasitas;
  final Widget child;

  const IslamicOrnament({
    super.key,
    required this.warna,
    this.opasitas = 0.08,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Latar pola
        Positioned(
          right: -20,
          top: -20,
          child: CustomPaint(
            size: const Size(160, 160),
            painter: IslamicOrnamentPainter(
              warna: warna,
              opasitas: opasitas,
            ),
          ),
        ),
        Positioned(
          left: -30,
          bottom: -30,
          child: CustomPaint(
            size: const Size(120, 120),
            painter: IslamicOrnamentPainter(
              warna: warna,
              opasitas: opasitas * 0.7,
            ),
          ),
        ),
        // Konten
        child,
      ],
    );
  }
}
