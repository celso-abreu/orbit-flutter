import 'package:flutter/widgets.dart';

import '../theme/orbit_theme.dart';

/// `AnimatedSize` que respeita "reduzir movimento".
///
/// Com `Duration.zero` o `AnimatedSize` do Flutter dispara a asserção
/// "RenderAnimatedSize was mutated in its own performLayout" (o controller
/// termina dentro do layout). Com movimento reduzido não há o que animar: o
/// filho é mostrado direto, no tamanho final. Achado pelo
/// `test/reduce_motion_test.dart`.
class OrbitAnimatedSize extends StatelessWidget {
  const OrbitAnimatedSize({
    super.key,
    required this.duration,
    required this.child,
    this.curve = OrbitMotion.emphasized,
    this.alignment = Alignment.center,
  });

  /// Normalmente `OrbitMotion.of(context, ...)`, que já zera com movimento
  /// reduzido.
  final Duration duration;
  final Curve curve;
  final AlignmentGeometry alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (duration == Duration.zero) return child;
    return AnimatedSize(
      duration: duration,
      curve: curve,
      alignment: alignment,
      child: child,
    );
  }
}
