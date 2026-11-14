import 'dart:math' as math;

import 'package:flutter/rendering.dart';

/// Converte [source] em um caminho tracejado.
///
/// O tracejado é a forma (não a cor) que sinaliza o modo anônimo, para que o
/// estado não dependa só de cor (WCAG 1.4.1).
Path dashPath(Path source, {required double dash, required double gap}) {
  final result = Path();
  for (final metric in source.computeMetrics()) {
    var distance = 0.0;
    while (distance < metric.length) {
      final end = math.min(distance + dash, metric.length);
      result.addPath(metric.extractPath(distance, end), Offset.zero);
      distance = end + gap;
    }
  }
  return result;
}

/// Contorno tracejado de retângulo arredondado, desenhado por dentro.
class OrbitDashedBorderPainter extends CustomPainter {
  const OrbitDashedBorderPainter({
    required this.color,
    required this.radius,
    this.width = 1.5,
    this.dash = 5,
    this.gap = 4,
  });

  final Color color;
  final double radius;
  final double width;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(width / 2);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    canvas.drawPath(
      dashPath(Path()..addRRect(rrect), dash: dash, gap: gap),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
  }

  @override
  bool shouldRepaint(OrbitDashedBorderPainter old) =>
      old.color != color ||
      old.radius != radius ||
      old.width != width ||
      old.dash != dash ||
      old.gap != gap;
}
