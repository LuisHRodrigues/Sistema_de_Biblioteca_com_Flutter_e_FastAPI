import 'package:material_ui/material_ui.dart';

import '../theme/cores.dart';
import '../theme/tipografia.dart';
import 'icones.dart';

class ItemNavegacao {
  const ItemNavegacao(this.icone, this.rotulo);

  final TipoIcone icone;
  final String rotulo;
}

/// Barra inferior: linha fina no topo e um traço escuro sobre a aba ativa.
class BarraNavegacao extends StatelessWidget {
  const BarraNavegacao({
    super.key,
    required this.itens,
    required this.indice,
    required this.aoSelecionar,
    required this.recuoIndicador,
    required this.centroIcones,
  });

  final List<ItemNavegacao> itens;
  final int indice;
  final ValueChanged<int> aoSelecionar;

  /// Distância do traço até as bordas da célula (9 no cliente, 3 no bibliotecário).
  final double recuoIndicador;

  /// Altura (a partir do topo da barra) onde fica o centro dos ícones.
  final double centroIcones;

  @override
  Widget build(BuildContext context) {
    final inferior = MediaQuery.paddingOf(context).bottom;
    return Container(
      decoration: const BoxDecoration(
        color: Cores.superficie,
        border: Border(
          top: BorderSide(color: Cores.linhaNavegacao, width: 0.6),
        ),
      ),
      padding: EdgeInsets.only(bottom: inferior > 22 ? inferior : 22),
      child: SizedBox(
        height: 49.4,
        child: Row(
          children: [
            for (final (i, item) in itens.indexed)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => aoSelecionar(i),
                  child: _Celula(
                    item: item,
                    ativo: i == indice,
                    recuo: recuoIndicador,
                    centro: centroIcones,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Celula extends StatelessWidget {
  const _Celula({
    required this.item,
    required this.ativo,
    required this.recuo,
    required this.centro,
  });

  final ItemNavegacao item;
  final bool ativo;
  final double recuo;
  final double centro;

  @override
  Widget build(BuildContext context) {
    final cor = ativo ? Cores.texto : Cores.iconeInativo;
    return Stack(
      children: [
        if (ativo)
          Positioned(
            top: 0,
            left: recuo,
            right: recuo,
            height: 2,
            child: const ColoredBox(color: Cores.texto),
          ),
        Positioned(
          top: centro - item.icone.altura / 2,
          left: 0,
          right: 0,
          child: Center(child: Icone(item.icone, cor: cor)),
        ),
        Positioned(
          top: 37,
          left: 0,
          right: 0,
          child: Text(
            item.rotulo,
            style: Tipo.navegacao.copyWith(color: cor),
            maxLines: 1,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}
