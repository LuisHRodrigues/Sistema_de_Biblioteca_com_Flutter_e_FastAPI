import 'package:material_ui/material_ui.dart';

import 'barra_navegacao.dart';

/// Scaffold com barra inferior. Cada aba tem sua própria pilha de navegação,
/// assim a barra continua visível ao abrir um detalhe (ex.: livro dentro do Acervo).
class ShellComAbas extends StatefulWidget {
  const ShellComAbas({
    super.key,
    required this.itens,
    required this.abas,
    required this.recuoIndicador,
    required this.centroIcones,
    this.controlador,
  });

  final List<ItemNavegacao> itens;
  final List<WidgetBuilder> abas;
  final double recuoIndicador;
  final double centroIcones;
  final ControladorAbas? controlador;

  @override
  State<ShellComAbas> createState() => _ShellComAbasState();
}

/// Permite que uma tela troque de aba (ex.: "Novo empréstimo" no Início).
class ControladorAbas extends ChangeNotifier {
  int _indice = 0;
  int get indice => _indice;

  void ir(int indice) {
    _indice = indice;
    notifyListeners();
  }
}

class _ShellComAbasState extends State<ShellComAbas> {
  late final ControladorAbas _controlador =
      widget.controlador ?? ControladorAbas();
  late final _navegadores = List.generate(
    widget.abas.length,
    (_) => GlobalKey<NavigatorState>(),
  );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controlador,
      builder: (context, _) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          final nav = _navegadores[_controlador.indice].currentState;
          if (nav != null && nav.canPop()) {
            nav.pop();
          } else if (_controlador.indice != 0) {
            _controlador.ir(0);
          }
        },
        child: Scaffold(
          body: IndexedStack(
            index: _controlador.indice,
            children: [
              for (final (i, aba) in widget.abas.indexed)
                Navigator(
                  key: _navegadores[i],
                  onGenerateRoute: (_) => MaterialPageRoute(builder: aba),
                ),
            ],
          ),
          bottomNavigationBar: BarraNavegacao(
            itens: widget.itens,
            indice: _controlador.indice,
            recuoIndicador: widget.recuoIndicador,
            centroIcones: widget.centroIcones,
            aoSelecionar: (i) {
              if (i == _controlador.indice) {
                // Tocar na aba atual volta para a raiz dela.
                _navegadores[i].currentState?.popUntil((r) => r.isFirst);
              } else {
                _controlador.ir(i);
              }
            },
          ),
        ),
      ),
    );
  }
}
