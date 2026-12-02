import 'package:material_ui/material_ui.dart';

import '../theme/cores.dart';
import '../theme/tipografia.dart';

/// Campo de texto com borda, no estilo do design (sem label).
class CampoTexto extends StatelessWidget {
  const CampoTexto({
    super.key,
    required this.controller,
    this.dica,
    this.senha = false,
    this.teclado,
    this.acao,
    this.aoEnviar,
    this.aoMudar,
    this.prefixo,
    this.altura = 50,
    this.maiusculas = false,
  });

  final TextEditingController controller;
  final String? dica;
  final bool senha;
  final TextInputType? teclado;
  final TextInputAction? acao;
  final ValueChanged<String>? aoEnviar;
  final ValueChanged<String>? aoMudar;
  final Widget? prefixo;
  final double altura;
  final bool maiusculas;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: altura,
      decoration: BoxDecoration(
        color: Cores.superficie,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Cores.bordaCampo),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 13.7),
      child: Row(
        children: [
          ?prefixo,
          Expanded(
            child: TextField(
              controller: controller,
              obscureText: senha,
              keyboardType: teclado,
              textInputAction: acao,
              onSubmitted: aoEnviar,
              onChanged: aoMudar,
              textCapitalization: maiusculas
                  ? TextCapitalization.characters
                  : TextCapitalization.none,
              style: Tipo.corpo,
              cursorHeight: 20,
              decoration: InputDecoration.collapsed(
                hintText: dica,
                hintStyle: Tipo.corpoSecundario,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Label em cima + campo.
class CampoComLabel extends StatelessWidget {
  const CampoComLabel({
    super.key,
    required this.label,
    required this.campo,
    this.ajuda,
    this.espaco = 8.3,
  });

  final String label;
  final Widget campo;
  final Widget? ajuda;

  /// Distância entre o label e o campo.
  final double espaco;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Tipo.label),
        SizedBox(height: espaco),
        campo,
        if (ajuda != null) ...[const SizedBox(height: 3.3), ajuda!],
      ],
    );
  }
}
