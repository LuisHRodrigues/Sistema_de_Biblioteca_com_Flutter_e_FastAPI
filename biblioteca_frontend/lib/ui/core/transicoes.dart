import 'package:material_ui/material_ui.dart';

/// Transições entre telas. Cada tipo de tela usa uma animação:
///
/// - [RotaDetalhe]: abrir um item (livro, exemplares, cliente). A tela entra
///   pela direita e a de baixo recua um pouco, como quem "entra" no item.
/// - [RotaEscolha]: telas de escolher ou criar algo (escolher cliente, novo
///   cliente, recuperar senha). Sobem de baixo com fade, como uma folha.
/// - Trocar de aba: o `TabBarView` desliza para a esquerda ou para a direita,
///   conforme a aba escolhida fica antes ou depois da atual (ver ShellComAbas).
/// - Entrar e sair da conta: fade com um leve zoom (ver app.dart).
class RotaDetalhe<T> extends PageRouteBuilder<T> {
  RotaDetalhe({required WidgetBuilder builder})
    : super(
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (context, _, _) => builder(context),
        transitionsBuilder: (context, animacao, secundaria, child) {
          final entrada = CurvedAnimation(
            parent: animacao,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          final saida = CurvedAnimation(
            parent: secundaria,
            curve: Curves.easeOutCubic,
          );
          return SlideTransition(
            // A tela de baixo recua 25% enquanto a nova entra.
            position: Tween(
              begin: Offset.zero,
              end: const Offset(-0.25, 0),
            ).animate(saida),
            child: SlideTransition(
              position: Tween(
                begin: const Offset(1, 0),
                end: Offset.zero,
              ).animate(entrada),
              child: child,
            ),
          );
        },
      );

  /// Só recua quando a próxima tela também é um detalhe (não sob uma folha).
  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) =>
      nextRoute is RotaDetalhe;
}

class RotaEscolha<T> extends PageRouteBuilder<T> {
  RotaEscolha({required WidgetBuilder builder})
    : super(
        transitionDuration: const Duration(milliseconds: 340),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (context, _, _) => builder(context),
        transitionsBuilder: (context, animacao, _, child) {
          final curva = CurvedAnimation(
            parent: animacao,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: curva,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, 0.12),
                end: Offset.zero,
              ).animate(curva),
              child: child,
            ),
          );
        },
      );
}

/// Login <-> área logada: a tela nova aparece com fade e um zoom de 96% a 100%.
Widget transicaoDeSessao(Widget child, Animation<double> animacao) {
  final curva = CurvedAnimation(parent: animacao, curve: Curves.easeOutCubic);
  return FadeTransition(
    opacity: curva,
    child: ScaleTransition(
      scale: Tween(begin: 0.96, end: 1.0).animate(curva),
      child: child,
    ),
  );
}
