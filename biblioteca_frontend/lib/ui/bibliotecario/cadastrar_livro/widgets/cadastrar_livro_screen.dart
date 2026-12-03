import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../domain/models/livro.dart';
import '../../../core/theme/cores.dart';
import '../../../core/theme/tipografia.dart';
import '../../../core/widgets/botoes.dart';
import '../../../core/widgets/campo.dart';
import '../../../core/widgets/estado.dart';
import '../../../core/widgets/icones.dart';
import '../../../core/mascaras.dart';
import '../../../core/validadores.dart';
import '../view_models/cadastrar_livro_view_model.dart';

class CadastrarLivroScreen extends StatelessWidget {
  const CadastrarLivroScreen({
    super.key,
    required this.aoVerExemplares,
    required this.aoCadastrar,
  });

  /// Link "Exemplares": escolher um livro do acervo para gerenciar os exemplares.
  final VoidCallback aoVerExemplares;

  /// Depois de salvar, abre os exemplares do livro novo.
  final ValueChanged<Livro> aoCadastrar;

  static const _alturaCampo = 47.3;

  Future<void> _salvar(BuildContext context) async {
    final viewModel = context.read<CadastrarLivroViewModel>();
    final livro = await viewModel.salvar();
    if (livro != null && context.mounted) {
      avisar(context, 'Livro cadastrado');
      aoCadastrar(livro);
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget campo(
      String label,
      TextEditingController c, {
      String? dica,
      TextInputType? teclado,
      Widget? ajuda,
      double espaco = 6.2,
      FormFieldValidator<String>? validador,
      bool mostrarErro = true,
      List<TextInputFormatter>? formatadores,
    }) => CampoComLabel(
      label: label,
      espaco: espaco,
      ajuda: ajuda,
      campo: CampoTexto(
        controller: c,
        dica: dica,
        teclado: teclado,
        altura: _alturaCampo,
        validador: validador,
        mostrarErro: mostrarErro,
        formatadores: formatadores,
      ),
    );
    return SafeArea(
      bottom: false,
      child: Consumer<CadastrarLivroViewModel>(
        builder: (context, vm, _) {
          final valido = vm.isbnValido;
          return Form(
            key: vm.formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 30.4, 24, 24),
              children: [
                Row(
                  children: [
                    Text('Cadastrar livro', style: Tipo.tituloTela),
                    const Spacer(),
                    BotaoContorno(
                      'Acessar Exemplares',
                      onPressed: aoVerExemplares,
                    ),
                  ],
                ),
                const SizedBox(height: 22.7),
                campo(
                  'ISBN',
                  vm.isbn,
                  teclado: TextInputType.number,
                  formatadores: mascaraIsbn,
                  validador: Validar.isbn,
                  // A linha de ajuda já diz se o ISBN é válido (como no design).
                  mostrarErro: false,
                  ajuda: Text(
                    valido == null
                        ? ' '
                        : (valido ? 'ISBN válido' : 'ISBN inválido'),
                    style: Tipo.w(
                      13,
                      400,
                      cor: valido == false ? Cores.vermelhoTexto : Cores.texto,
                    ),
                  ),
                ),
                const SizedBox(height: 16.4),
                campo(
                  'Título',
                  vm.titulo,
                  espaco: 7.8,
                  validador: Validar.obrigatorio('o título'),
                ),
                const SizedBox(height: 12.6),
                campo(
                  'Autor',
                  vm.autor,
                  espaco: 6.6,
                  validador: Validar.obrigatorio('o autor'),
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: campo(
                        'Editora',
                        vm.editora,
                        dica: 'Nome da editora',
                        espaco: 5.9,
                        validador: Validar.obrigatorio('a editora'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: campo(
                        'Ano',
                        vm.ano,
                        teclado: TextInputType.number,
                        espaco: 5.9,
                        validador: Validar.ano,
                        formatadores: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(4),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12.7),
                Container(
                  height: 58,
                  padding: const EdgeInsets.only(left: 15.3, right: 14.3),
                  decoration: BoxDecoration(
                    color: Cores.superficie,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Cores.bordaCard),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Quantidade de exemplares iniciais',
                          style: Tipo.w(14, 400),
                        ),
                      ),
                      _BotaoQuadrado(
                        TipoIcone.menos,
                        onTap: () => vm.mudarExemplares(-1),
                      ),
                      SizedBox(
                        width: 39.7,
                        child: Text(
                          '${vm.exemplaresIniciais}',
                          textAlign: TextAlign.center,
                          style: Tipo.w(22.5, 600),
                        ),
                      ),
                      _BotaoQuadrado(
                        TipoIcone.mais,
                        onTap: () => vm.mudarExemplares(1),
                      ),
                    ],
                  ),
                ),
                if (vm.erro != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    vm.erro!,
                    style: Tipo.w(13, 500, cor: Cores.vermelhoTexto),
                  ),
                ],
                const SizedBox(height: 12.7),
                BotaoPrimario(
                  'Salvar livro',
                  onPressed: () => _salvar(context),
                  carregando: vm.salvando,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _BotaoQuadrado extends StatelessWidget {
  const _BotaoQuadrado(this.icone, {required this.onTap});

  final TipoIcone icone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Cores.superficie,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Cores.bordaCampo),
      ),
      child: Icone(icone, cor: Cores.texto),
    ),
  );
}
