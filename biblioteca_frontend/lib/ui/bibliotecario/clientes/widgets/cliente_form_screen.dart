import 'package:material_ui/material_ui.dart';

import '../../../core/theme/cores.dart';
import '../../../core/theme/tipografia.dart';
import '../../../core/widgets/botoes.dart';
import '../../../core/widgets/campo.dart';
import '../../../core/widgets/estado.dart';
import '../../../core/widgets/voltar.dart';
import '../view_models/cliente_form_view_model.dart';

/// Cadastro e edição de cliente (não há tela no design: segue o mesmo estilo).
class ClienteFormScreen extends StatelessWidget {
  const ClienteFormScreen({super.key, required this.viewModel});

  final ClienteFormViewModel viewModel;

  Future<void> _salvar(BuildContext context) async {
    if (await viewModel.salvar() && context.mounted) {
      avisar(
        context,
        viewModel.editando ? 'Cliente atualizado' : 'Cliente cadastrado',
      );
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _remover(BuildContext context) async {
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
    final vm = viewModel;
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: vm,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.fromLTRB(24, 30.67, 24, 24),
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.only(left: 7.33),
                  child: BotaoVoltar(),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                vm.editando ? 'Editar cliente' : 'Novo cliente',
                style: Tipo.tituloTela,
              ),
              const SizedBox(height: 20),
              CampoComLabel(
                label: 'Nome',
                campo: CampoTexto(controller: vm.nome),
              ),
              const SizedBox(height: 16),
              CampoComLabel(
                label: 'E-mail',
                campo: CampoTexto(
                  controller: vm.email,
                  teclado: TextInputType.emailAddress,
                ),
              ),
              const SizedBox(height: 16),
              if (!vm.editando) ...[
                CampoComLabel(
                  label: 'CPF',
                  campo: CampoTexto(
                    controller: vm.cpf,
                    teclado: TextInputType.number,
                  ),
                ),
                const SizedBox(height: 16),
              ],
              CampoComLabel(
                label: 'Telefone',
                campo: CampoTexto(
                  controller: vm.telefone,
                  teclado: TextInputType.phone,
                ),
              ),
              const SizedBox(height: 16),
              CampoComLabel(
                label: vm.editando ? 'Nova senha (opcional)' : 'Senha',
                campo: CampoTexto(controller: vm.senha, senha: true),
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
    );
  }
}
