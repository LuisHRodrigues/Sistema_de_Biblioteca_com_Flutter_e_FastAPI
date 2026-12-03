import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/cores.dart';
import '../../../core/theme/tipografia.dart';
import '../../../core/widgets/botoes.dart';
import '../../../core/widgets/campo.dart';
import '../../../core/widgets/estado.dart';
import '../../../core/widgets/voltar.dart';
import '../../../core/mascaras.dart';
import '../../../core/validadores.dart';
import '../view_models/cliente_form_view_model.dart';

/// Cadastro e edição de cliente (não há tela no design: segue o mesmo estilo).
class ClienteFormScreen extends StatelessWidget {
  const ClienteFormScreen({super.key});

  Future<void> _salvar(BuildContext context) async {
    final viewModel = context.read<ClienteFormViewModel>();
    if (await viewModel.salvar() && context.mounted) {
      avisar(
        context,
        viewModel.editando ? 'Cliente atualizado' : 'Cliente cadastrado',
      );
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _remover(BuildContext context) async {
    final viewModel = context.read<ClienteFormViewModel>();
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Cores.superficie,
        title: Text('Remover cliente?', style: Tipo.w(17.25, 600)),
        content: Text(
          'Essa ação não pode ser desfeita.',
          style: Tipo.w(14, 400),
        ),
        actions: [
          BotaoTexto(
            'Cancelar',
            onPressed: () => Navigator.of(context).pop(false),
          ),
          const SizedBox(width: 12),
          BotaoTexto(
            'Remover',
            onPressed: () => Navigator.of(context).pop(true),
            estilo: Tipo.botao.copyWith(color: Cores.vermelhoTexto),
          ),
        ],
      ),
    );
    if (confirmar == true && await viewModel.remover() && context.mounted) {
      avisar(context, 'Cliente removido');
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<ClienteFormViewModel>(
          builder: (context, vm, _) => Form(
            key: vm.formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 30.67, 24, 24),
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.only(left: 7.33),
                    child: BotaoVoltar(),
                  ),
                ),
                const SizedBox(height: 30.7),
                Text(
                  vm.editando ? 'Editar cliente' : 'Novo cliente',
                  style: Tipo.tituloTela,
                ),
                const SizedBox(height: 20),
                CampoComLabel(
                  label: 'Nome',
                  campo: CampoTexto(
                    controller: vm.nome,
                    validador: Validar.obrigatorio('o nome'),
                  ),
                ),
                const SizedBox(height: 16),
                CampoComLabel(
                  label: 'E-mail',
                  campo: CampoTexto(
                    controller: vm.email,
                    validador: Validar.email,
                    teclado: TextInputType.emailAddress,
                  ),
                ),
                const SizedBox(height: 16),
                if (!vm.editando) ...[
                  CampoComLabel(
                    label: 'CPF',
                    campo: CampoTexto(
                      controller: vm.cpf,
                      validador: Validar.cpf,
                      teclado: TextInputType.number,
                      formatadores: const [Mascara.cpf],
                      dica: '000.000.000-00',
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                CampoComLabel(
                  label: 'Telefone',
                  campo: CampoTexto(
                    controller: vm.telefone,
                    validador: Validar.telefone,
                    teclado: TextInputType.number,
                    formatadores: const [Mascara.telefone],
                    dica: '(00) 00000-0000',
                  ),
                ),
                const SizedBox(height: 16),
                CampoComLabel(
                  label: vm.editando ? 'Nova senha (opcional)' : 'Senha',
                  campo: CampoTexto(
                    controller: vm.senha,
                    senha: true,
                    validador: Validar.senhaNova(opcional: vm.editando),
                  ),
                ),
                if (vm.erro != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    vm.erro!,
                    style: Tipo.w(13, 500, cor: Cores.vermelhoTexto),
                  ),
                ],
                const SizedBox(height: 24),
                BotaoPrimario(
                  'Salvar',
                  onPressed: () => _salvar(context),
                  carregando: vm.salvando,
                ),
                if (vm.editando) ...[
                  const SizedBox(height: 10.7),
                  BotaoSecundario(
                    'Remover cliente',
                    onPressed: () => _remover(context),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
