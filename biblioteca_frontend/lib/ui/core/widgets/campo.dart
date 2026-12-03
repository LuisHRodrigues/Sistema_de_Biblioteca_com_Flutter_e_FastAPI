import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/cores.dart';
import '../theme/tipografia.dart';

/// Campo de texto com borda, no estilo do design (sem label).
///
/// É um [FormField]: dentro de um [Form], o [validador] roda no
/// `formKey.currentState!.validate()` e a mensagem aparece embaixo do campo,
/// com a borda em vermelho. Sem erro, o visual é o mesmo do design.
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
    this.validador,
    this.mostrarErro = true,
    this.formatadores,
    this.sufixo,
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
  final FormFieldValidator<String>? validador;

  /// false quando a tela já mostra a mensagem em outro lugar (só a borda fica vermelha).
  final bool mostrarErro;

  /// Máscaras e limites do texto (ver `mascaras.dart`).
  final List<TextInputFormatter>? formatadores;

  /// Widget no fim do campo (ex.: botão de mostrar a senha).
  final Widget? sufixo;

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      validator: validador == null ? null : (_) => validador!(controller.text),
      builder: (estado) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: altura,
            decoration: BoxDecoration(
              color: Cores.superficie,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: estado.hasError ? Cores.vermelhoTexto : Cores.bordaCampo,
              ),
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
                    inputFormatters: formatadores,
                    onChanged: (valor) {
                      // Depois do primeiro erro, revalida enquanto digita.
                      if (estado.hasError) estado.validate();
                      aoMudar?.call(valor);
                    },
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
                ?sufixo,
              ],
            ),
          ),
          if (estado.hasError && mostrarErro)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                estado.errorText!,
                style: Tipo.w(12.5, 500, cor: Cores.vermelhoTexto),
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
