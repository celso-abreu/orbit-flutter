import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/orbit_theme.dart';
import 'orbit_dashed.dart';

/// Marca do Orbit: um núcleo (você) e um satélite em órbita inclinada.
///
/// Desenhada com [CustomPainter], sem asset. No modo anônimo ("eclipse") a
/// órbita fica tracejada, o núcleo fica vazado e o satélite some: a forma muda,
/// não só a cor. A marca é estática; a atividade é indicada por
/// [OrbitActivity].
class OrbitMark extends StatelessWidget {
  const OrbitMark({super.key, this.size = 44, this.eclipse = false});

  final double size;
  final bool eclipse;

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _OrbitMarkPainter(
            ring: eclipse ? colors.eclipse : colors.lineStrong,
            core: eclipse ? colors.eclipse : colors.contentPrimary,
            satellite: colors.accent,
            eclipse: eclipse,
          ),
        ),
      ),
    );
  }
}

class _OrbitMarkPainter extends CustomPainter {
  const _OrbitMarkPainter({
    required this.ring,
    required this.core,
    required this.satellite,
    required this.eclipse,
  });

  final Color ring;
  final Color core;
  final Color satellite;
  final bool eclipse;

  /// Inclinação da órbita (graus).
  static const _tilt = -28.0;

  @override
  void paint(Canvas canvas, Size size) {
    // Desenho em uma grade de 44 × 44, escalada para o tamanho pedido.
    final scale = size.shortestSide / 44;
    canvas
      ..save()
      ..scale(scale);
    const center = Offset(22, 22);
    final ringPaint = Paint()
      ..color = ring
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(_tilt * math.pi / 180);
    final orbit = Path()
      ..addOval(Rect.fromCenter(center: Offset.zero, width: 38, height: 18));
    canvas
      ..drawPath(eclipse ? dashPath(orbit, dash: 3, gap: 3) : orbit, ringPaint)
      ..restore();

    if (eclipse) {
      canvas.drawCircle(center, 6.5, ringPaint..color = core);
    } else {
      canvas
        ..drawCircle(center, 6.5, Paint()..color = core)
        ..drawCircle(const Offset(37.2, 13.4), 2.6, Paint()..color = satellite);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OrbitMarkPainter old) =>
      old.ring != ring ||
      old.core != core ||
      old.satellite != satellite ||
      old.eclipse != eclipse;
}

/// Indicador único de atividade: um arco âmbar girando sobre um trilho.
///
/// Só deve estar montado **enquanto** algo acontece. Com "reduzir movimento"
/// ativo, o arco fica parado (o estado é anunciado pelo Semantics de quem o
/// usa). Usa [RepaintBoundary] para que a rotação não redesenhe o texto ao lado.
class OrbitActivity extends StatefulWidget {
  const OrbitActivity({super.key, this.size = 16});

  final double size;

  @override
  State<OrbitActivity> createState() => _OrbitActivityState();
}

class _OrbitActivityState extends State<OrbitActivity>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: OrbitMotion.orbitPeriod,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (OrbitMotion.reduced(context)) {
      _controller
        ..stop()
        ..value = 0.125;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox.square(
          dimension: widget.size,
          child: CustomPaint(
            painter: _ArcPainter(
              turns: _controller,
              track: colors.lineHairline,
              arc: colors.accent,
            ),
          ),
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  _ArcPainter({required this.turns, required this.track, required this.arc})
      : super(repaint: turns);

  final Animation<double> turns;
  final Color track;
  final Color arc;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.shortestSide / 8;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawOval(rect, paint..color = track)
      ..drawArc(
        rect,
        turns.value * 2 * math.pi - math.pi / 2,
        math.pi / 2,
        false,
        paint..color = arc,
      );
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.turns != turns || old.track != track || old.arc != arc;
}
