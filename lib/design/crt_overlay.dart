import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// Desktop `.nobaro-crt-overlay` (index.css): 1px rgba(0,0,0,0.16) scanline
/// every 3px plus a radial vignette (transparent until 62%, 0.28 black at
/// the farthest corner). Pointer-transparent, sits on top of everything.
class CrtOverlay extends StatelessWidget {
  const CrtOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _CrtPainter(),
        size: Size.infinite,
      ),
    );
  }
}

class _CrtPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()..color = const Color(0x29000000);
    for (double y = 0; y < size.height; y += 3) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1), line);
    }
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.sqrt(center.dx * center.dx + center.dy * center.dy);
    final vignette = Paint()
      ..shader = ui.Gradient.radial(
        center,
        radius,
        const [Color(0x00000000), Color(0x47000000)],
        const [0.62, 1.0],
      );
    canvas.drawRect(Offset.zero & size, vignette);
  }

  @override
  bool shouldRepaint(covariant _CrtPainter oldDelegate) => false;
}
