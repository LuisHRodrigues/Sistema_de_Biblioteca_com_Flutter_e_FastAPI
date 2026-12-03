import 'package:material_ui/material_ui.dart';

import '../transicoes.dart';
import 'barra_navegacao.dart';

/// Scaffold com abas na parte de baixo (DefaultTabController + TabBarView).
///
/// Cada aba tem sua própria pilha de navegação, assim a barra continua
/// visível ao abrir um detalhe (ex.: livro dentro do Acervo). As abas não
/// deslizam com o dedo: a troca é só pela barra, como no design. Ao trocar,
/// a tela desliza para a esquerda ou para a direita, conforme a posição da aba.
///
/// Qualquer tela dentro do shell pode trocar de aba com
/// `DefaultTabController.of(context).animateTo(i)`.
class ShellComAbas extends StatelessWidget {
  const ShellComAbas({
    super.key,
    required this.itens,
    required this.abas,
    required this.recuoIndicador,
    required this.centroIcones,
    this.abaInicial = 0,
  });

  final List<ItemNavegacao> itens;
  final List<WidgetBuilder> abas;
  final double recuoIndicador;
  final double centroIcones;
  final int abaInicial;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: abas.length,
      initialIndex: abaInicial,
      // Ao trocar de aba, desliza para o lado da aba escolhida.
      animationDuration: const Duration(milliseconds: 280),
      child: _Abas(
        itens: itens,
        abas: abas,
        recuoIndicador: recuoIndicador,
        centroIcones: centroIcones,
      ),
    );
  }
}

class _Abas extends StatefulWidget {
  const _Abas({
    required this.itens,
    required this.abas,
    required this.recuoIndicador,
    required this.centroIcones,
  });

  final List<ItemNavegacao> itens;
  final List<WidgetBuilder> abas;
  final double recuoIndicador;
  final double centroIcones;

  @override
  State<_Abas> createState() => _AbasState();
}

class _AbasState extends State<_Abas> {
  late final _navegadores = List.generate(
    widget.abas.length,
    (_) => GlobalKey<NavigatorState>(),
  );

  @override
  Widget build(BuildContext context) {
    final abas = DefaultTabController.of(context);
    return ListenableBuilder(
      listenable: abas,
      builder: (context, _) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          final nav = _navegadores[abas.index].currentState;
          if (nav != null && nav.canPop()) {
            nav.pop();
          } else if (abas.index != 0) {
            abas.animateTo(0);
          }
        },
        child: Scaffold(
          body: TabBarView(
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final (i, aba) in widget.abas.indexed)
                _ManterViva(
                  child: Navigator(
                    key: _navegadores[i],
                    onGenerateRoute: (_) => RotaDetalhe(builder: aba),
                  ),
                ),
            ],
          ),
          bottomNavigationBar: BarraNavegacao(
            itens: widget.itens,
            indice: abas.index,
            recuoIndicador: widget.recuoIndicador,
            centroIcones: widget.centroIcones,
            aoSelecionar: (i) {
              if (i == abas.index) {
                // Tocar na aba atual volta para a raiz dela.
                _navegadores[i].currentState?.popUntil((r) => r.isFirst);
              } else {
                abas.animateTo(i);
              }
            },
          ),
        ),
      ),
    );
  }
}

/// Mantém o estado da aba (lista carregada, rolagem, pilha) ao trocar de aba.
class _ManterViva extends StatefulWidget {
  const _ManterViva({required this.child});

  final Widget child;

  @override
  State<_ManterViva> createState() => _ManterVivaState();
}

class _ManterVivaState extends State<_ManterViva>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
