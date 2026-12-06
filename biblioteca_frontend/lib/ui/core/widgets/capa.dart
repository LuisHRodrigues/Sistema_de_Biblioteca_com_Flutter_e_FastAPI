import 'package:material_ui/material_ui.dart';

import '../theme/cores.dart';

/// Capa do livro. Sem [url], ou enquanto a imagem carrega, mostra um
/// retângulo colorido no lugar.
class CapaLivro extends StatelessWidget {
  const CapaLivro({
    super.key,
    required this.indice,
    this.url,
    this.largura = 52.7,
    this.altura = 76,
    this.raio = 4,
  });

  final int indice;

  /// Endereço da imagem da capa (vem da API).
  final String? url;
  final double largura;
  final double altura;
  final double raio;

  @override
  Widget build(BuildContext context) {
    final fundo = Container(
      width: largura,
      height: altura,
      decoration: BoxDecoration(
        color: Cores.capa(indice),
        borderRadius: BorderRadius.circular(raio),
      ),
    );
    if (url == null) return fundo;
    return ClipRRect(
      borderRadius: BorderRadius.circular(raio),
      child: Image.network(
        url!,
        width: largura,
        height: altura,
        fit: BoxFit.cover,
        // Aparece suavemente sobre o retângulo quando termina de carregar.
        frameBuilder: (context, imagem, quadro, sincrono) => Stack(
          children: [
            fundo,
            AnimatedOpacity(
              opacity: quadro == null ? 0 : 1,
              duration: sincrono
                  ? Duration.zero
                  : const Duration(milliseconds: 250),
              child: imagem,
            ),
          ],
        ),
        // Falhou (sem internet, imagem removida): fica o retângulo.
        errorBuilder: (context, erro, pilha) => fundo,
      ),
    );
  }
}
