import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Ícones do design, desenhados a partir das medidas das telas.
///
/// Cada ícone tem o tamanho exato da sua área de tinta (em pt), e os traços
/// ficam centrados meio traço para dentro dessa área.
enum TipoIcone {
  colunas(16.33, 16),
  marcador(10.67, 17),
  calendario(16.33, 16.67),
  usuario(14, 15),
  casa(16, 15.67),
  setaDireita(13.33, 10.33),
  setaEsquerda(13, 10.33),
  usuarios(17, 13.33),
  lupa(14.33, 14.33),
  voltar(8, 14.33),
  pontos(2.67, 14),
  scanner(29.33, 29),
  menos(8.67, 2.33),
  mais(9, 9);

  const TipoIcone(this.largura, this.altura);
  final double largura;
  final double altura;
}

class Icone extends StatelessWidget {
  const Icone(this.tipo, {super.key, required this.cor});

  final TipoIcone tipo;
  final Color cor;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: tipo.largura,
    height: tipo.altura,
    child: CustomPaint(painter: _Pintor(tipo, cor)),
  );
}

class _Pintor extends CustomPainter {
  _Pintor(this.tipo, this.cor);

  final TipoIcone tipo;
  final Color cor;

  static const _s = 1.25; // espessura do traço
  static const _h = _s / 2;

  Paint _traco({double largura = _s, StrokeJoin juncao = StrokeJoin.round}) =>
      Paint()
        ..color = cor
        ..style = PaintingStyle.stroke
        ..strokeWidth = largura
        ..strokeCap = StrokeCap.round
        ..strokeJoin = juncao;

  @override
  void paint(Canvas canvas, Size size) {
    final p = _traco();
    final w = size.width, h = size.height;
    switch (tipo) {
      case TipoIcone.colunas:
        canvas.drawRRect(
          RRect.fromLTRBR(_h, _h, 8 - _h, h - _h, const Radius.circular(1.6)),
          p,
        );
        canvas.drawRRect(
          RRect.fromLTRBR(
            8.33 + _h,
            _h,
            w - _h,
            h - _h,
            const Radius.circular(1.6),
          ),
          p,
        );
      case TipoIcone.marcador:
        final m = _traco(juncao: StrokeJoin.miter)..strokeCap = StrokeCap.butt;
        canvas.drawPath(
          Path()
            ..moveTo(_h, _h)
            ..lineTo(w - _h, _h)
            ..lineTo(w - _h, 16.2)
            ..lineTo(w / 2, 13.17)
            ..lineTo(_h, 16.2)
            ..close(),
          m,
        );
      case TipoIcone.calendario:
        canvas.drawRRect(
          RRect.fromLTRBR(_h, 2.33, w - _h, 16.0, const Radius.circular(2)),
          p,
        );
        canvas.drawLine(const Offset(_h, 7), Offset(w - _h, 7), p);
        canvas.drawLine(const Offset(4.5, _h), const Offset(4.5, 4.04), p);
        canvas.drawLine(const Offset(11.83, _h), const Offset(11.83, 4.04), p);
      case TipoIcone.usuario:
        canvas.drawCircle(const Offset(7, 3.83), 3.3, p);
        _arco(canvas, p, const Offset(7, 16.33), 6.375, 198, 342);
      case TipoIcone.casa:
        final m = _traco(juncao: StrokeJoin.miter)..strokeCap = StrokeCap.butt;
        canvas.drawPath(
          Path()
            ..moveTo(0.67, 15.0)
            ..lineTo(0.67, 6.3)
            ..lineTo(8.0, 0.9)
            ..lineTo(15.33, 6.3)
            ..lineTo(15.33, 15.0)
            ..close()
            ..moveTo(6.33, 15.0)
            ..lineTo(6.33, 10.33)
            ..lineTo(10.0, 10.33)
            ..lineTo(10.0, 15.0),
          m,
        );
      case TipoIcone.setaDireita:
        canvas.drawLine(Offset(_h, h / 2), Offset(w - _h, h / 2), p);
        canvas.drawPath(
          Path()
            ..moveTo(w - _h - 4.54, _h)
            ..lineTo(w - _h, h / 2)
            ..lineTo(w - _h - 4.54, h - _h),
          p,
        );
      case TipoIcone.setaEsquerda:
        canvas.drawLine(Offset(_h, h / 2), Offset(w - _h, h / 2), p);
        canvas.drawPath(
          Path()
            ..moveTo(_h + 4.54, _h)
            ..lineTo(_h, h / 2)
            ..lineTo(_h + 4.54, h - _h),
          p,
        );
      case TipoIcone.usuarios:
        canvas.drawOval(
          Rect.fromCenter(
            center: const Offset(5.67, 3.5),
            width: 5.42,
            height: 5.75,
          ),
          p,
        );
        _arco(canvas, p, const Offset(5.67, 13.33), 5.04, 187, 353);
        _arco(canvas, p, const Offset(10.6, 3.33), 2.4, -70, 70);
        _arco(canvas, p, const Offset(11.9, 13.33), 4.5, -75, -5);
      case TipoIcone.lupa:
        canvas.drawCircle(const Offset(6.2, 6.2), 5.575, p);
        canvas.drawLine(const Offset(10.4, 10.4), Offset(w - _h, h - _h), p);
      case TipoIcone.voltar:
        canvas.drawPath(
          Path()
            ..moveTo(w - _h, _h)
            ..lineTo(_h, h / 2)
            ..lineTo(w - _h, h - _h),
          p,
        );
      case TipoIcone.pontos:
        final f = Paint()..color = cor;
        for (final y in [1.17, 7.0, 12.83]) {
          canvas.drawCircle(Offset(w / 2, y), 1.33, f);
        }
      case TipoIcone.scanner:
        final g = _traco(largura: 2);
        const r = 2.2, a = 8.0; // raio do canto e tamanho de cada "L"
        void canto(double x, double y, double dx, double dy) => canvas.drawPath(
          Path()
            ..moveTo(x, y + dy * a)
            ..lineTo(x, y + dy * r)
            ..quadraticBezierTo(x, y, x + dx * r, y)
            ..lineTo(x + dx * a, y),
          g,
        );
        canto(1, 1, 1, 1);
        canto(w - 1, 1, -1, 1);
        canto(1, h - 1, 1, -1);
        canto(w - 1, h - 1, -1, -1);
        for (final x in [6.5, 11.33, 16.33, 23.17]) {
          canvas.drawLine(Offset(x, 9.33), Offset(x, 19.67), g);
        }
      case TipoIcone.menos:
        canvas.drawLine(
          Offset(1, h / 2),
          Offset(w - 1, h / 2),
          _traco(largura: 1.75),
        );
      case TipoIcone.mais:
        final g = _traco(largura: 1.75);
        canvas.drawLine(Offset(0.9, h / 2), Offset(w - 0.9, h / 2), g);
        canvas.drawLine(Offset(w / 2, 0.9), Offset(w / 2, h - 0.9), g);
    }
  }

  /// Arco de [de] a [ate] graus (0° = direita, sentido horário, como no Canvas).
  void _arco(
    Canvas canvas,
    Paint p,
    Offset centro,
    double raio,
    double de,
    double ate,
  ) {
    canvas.drawArc(
      Rect.fromCircle(center: centro, radius: raio),
      de * math.pi / 180,
      (ate - de) * math.pi / 180,
      false,
      p,
    );
  }

  @override
  bool shouldRepaint(_Pintor old) => old.tipo != tipo || old.cor != cor;
}
