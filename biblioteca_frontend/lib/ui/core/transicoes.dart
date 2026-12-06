import 'package:material_ui/material_ui.dart';

/// Transições entre telas:
///
/// - [RotaDetalhe]: abrir um item. Entra pela direita.
/// - [RotaEscolha]: escolher ou criar algo. Sobe de baixo com fade.
/// - Trocar de aba: desliza para o lado da aba (ver ShellComAbas).
/// - Entrar e sair da conta: fade com zoom (ver app.dart).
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
            // A tela de baixo recua um pouco.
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

  /// Só recua se a próxima tela também for um detalhe.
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

/// Entrar ou sair da conta: fade com leve zoom.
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
