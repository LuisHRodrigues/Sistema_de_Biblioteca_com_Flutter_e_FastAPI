import 'package:material_ui/material_ui.dart';

/// Logo da tela de login (quatro lombadas de livro).
class LogoBiblioteca extends StatelessWidget {
  const LogoBiblioteca({super.key});

  static const _barras = [
    (altura: 40.0, cor: Color(0xFFDFD8CC)),
    (altura: 48.0, cor: Color(0xFFEAE6DE)),
    (altura: 38.0, cor: Color(0xFFE8E1D7)),
    (altura: 45.0, cor: Color(0xFFE5DED4)),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final (i, b) in _barras.indexed) ...[
            if (i > 0) const SizedBox(width: 3),
            Container(
              width: 13,
              height: b.altura,
              decoration: BoxDecoration(
                color: b.cor,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
