import 'package:material_ui/material_ui.dart';

import '../theme/cores.dart';
import '../theme/tipografia.dart';
import 'botoes.dart';

/// Carregando / erro / lista vazia, no mesmo estilo das telas.
class EstadoCarregando extends StatelessWidget {
  const EstadoCarregando({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 48),
    child: Center(
      child: SizedBox.square(
        dimension: 24,
        child: CircularProgressIndicator(strokeWidth: 2, color: Cores.texto),
      ),
    ),
  );
}

class EstadoErro extends StatelessWidget {
  const EstadoErro(this.mensagem, {super.key, this.aoTentarDeNovo});

  final String mensagem;
  final VoidCallback? aoTentarDeNovo;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32),
    child: Column(
      children: [
        Text(mensagem, textAlign: TextAlign.center, style: Tipo.meta),
        if (aoTentarDeNovo != null) ...[
          const SizedBox(height: 16),
          SizedBox(
            width: 180,
            child: BotaoSecundario(
              'Tentar de novo',
              onPressed: aoTentarDeNovo,
              altura: 40,
            ),
          ),
        ],
      ],
    ),
  );
}

class EstadoVazio extends StatelessWidget {
  const EstadoVazio(this.mensagem, {super.key});

  final String mensagem;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32),
    child: Center(
      child: Text(mensagem, textAlign: TextAlign.center, style: Tipo.meta),
    ),
  );
}

/// Mostra uma mensagem rápida no rodapé (erros de ação, confirmações).
void avisar(BuildContext context, String mensagem) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(mensagem, style: Tipo.w(14, 500, cor: Colors.white)),
        backgroundColor: Cores.texto,
        behavior: SnackBarBehavior.floating,
      ),
    );
}
