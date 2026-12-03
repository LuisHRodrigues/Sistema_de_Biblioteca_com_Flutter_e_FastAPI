import 'package:material_ui/material_ui.dart';

import '../theme/cores.dart';
import '../theme/tipografia.dart';

class _BotaoBase extends StatelessWidget {
  const _BotaoBase({
    required this.texto,
    required this.onPressed,
    required this.fundo,
    required this.corTexto,
    this.borda,
    this.carregando = false,
    this.altura = 50,
  });

  final String texto;
  final VoidCallback? onPressed;
  final Color fundo;
  final Color corTexto;
  final Color? borda;
  final bool carregando;
  final double altura;

  @override
  Widget build(BuildContext context) {
    final ativo = onPressed != null && !carregando;
    return Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: ativo ? onPressed : null,
        child: Container(
          height: altura,
          width: double.infinity,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fundo,
            borderRadius: BorderRadius.circular(6),
            border: borda == null ? null : Border.all(color: borda!),
          ),
          child: carregando
              ? SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: corTexto,
                  ),
                )
              // Botões baixos (dentro de cards) usam texto menor, como no design.
              : Text(
                  texto,
                  style: (altura < 48 ? Tipo.w(14, 600) : Tipo.botao).copyWith(
                    color: corTexto,
                  ),
                ),
        ),
      ),
    );
  }
}

/// Botão escuro (ação principal).
class BotaoPrimario extends StatelessWidget {
  const BotaoPrimario(
    this.texto, {
    super.key,
    this.onPressed,
    this.carregando = false,
    this.altura = 50,
  });

  final String texto;
  final VoidCallback? onPressed;
  final bool carregando;
  final double altura;

  @override
  Widget build(BuildContext context) => _BotaoBase(
    texto: texto,
    onPressed: onPressed,
    carregando: carregando,
    altura: altura,
    fundo: Cores.texto,
    corTexto: Colors.white,
  );
}

/// Botão branco com borda (ação secundária).
class BotaoSecundario extends StatelessWidget {
  const BotaoSecundario(
    this.texto, {
    super.key,
    this.onPressed,
    this.carregando = false,
    this.altura = 50,
  });

  final String texto;
  final VoidCallback? onPressed;
  final bool carregando;
  final double altura;

  @override
  Widget build(BuildContext context) => _BotaoBase(
    texto: texto,
    onPressed: onPressed,
    carregando: carregando,
    altura: altura,
    fundo: Cores.superficie,
    corTexto: Cores.texto,
    borda: Cores.bordaCampo,
  );
}

/// Botão compacto com borda escura e sombra suave, para ações em cabeçalhos
/// que precisam parecer clicáveis (ex.: "Exemplares" no Acervo).
class BotaoContorno extends StatelessWidget {
  const BotaoContorno(this.texto, {super.key, this.onPressed, this.estilo});

  final String texto;
  final VoidCallback? onPressed;
  final TextStyle? estilo;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onPressed,
    child: MouseRegion(
      cursor: onPressed == null ? MouseCursor.defer : SystemMouseCursors.click,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: Cores.superficie,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Cores.texto),
          boxShadow: const [
            BoxShadow(
              color: Color(0x26000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Text(texto, style: estilo ?? Tipo.w(14, 600)),
      ),
    ),
  );
}

/// Link de texto ("Esqueci minha senha").
class BotaoTexto extends StatelessWidget {
  const BotaoTexto(this.texto, {super.key, this.onPressed, this.estilo});

  final String texto;
  final VoidCallback? onPressed;
  final TextStyle? estilo;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onPressed,
    child: Text(texto, style: estilo ?? Tipo.botao),
  );
}
