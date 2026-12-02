import 'dart:ui' show PathMetric;

import 'package:material_ui/material_ui.dart';

/// Caixa com borda tracejada (área do leitor de código).
class CaixaTracejada extends StatelessWidget {
  const CaixaTracejada({
    super.key,
    required this.child,
    required this.cor,
    this.raio = 8,
  });

  final Widget child;
  final Color cor;
  final double raio;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _Tracejado(cor, raio),
    child: ClipRRect(borderRadius: BorderRadius.circular(raio), child: child),
  );
}

class _Tracejado extends CustomPainter {
  _Tracejado(this.cor, this.raio);

  final Color cor;
  final double raio;

  static const _traco = 2.2;
  static const _espaco = 1.3;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(0.5),
      Radius.circular(raio),
    );
    final paint = Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final PathMetric m in (Path()..addRRect(rect)).computeMetrics()) {
      for (var d = 0.0; d < m.length; d += _traco + _espaco) {
        canvas.drawPath(m.extractPath(d, d + _traco), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Tracejado old) => old.cor != cor || old.raio != raio;
}
