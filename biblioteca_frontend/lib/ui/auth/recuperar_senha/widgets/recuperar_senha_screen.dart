import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/cores.dart';
import '../../../core/theme/tipografia.dart';
import '../../../core/widgets/botoes.dart';
import '../../../core/widgets/campo.dart';
import '../../../core/widgets/voltar.dart';
import '../../../core/validadores.dart';
import '../view_models/recuperar_senha_view_model.dart';

class RecuperarSenhaScreen extends StatelessWidget {
  const RecuperarSenhaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<RecuperarSenhaViewModel>(
          builder: (context, viewModel, _) => Form(
            key: viewModel.formKey,
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 39),
                        const Padding(
                          padding: EdgeInsets.only(left: 7.33),
                          child: BotaoVoltar(),
                        ),
                        const SizedBox(height: 42.67),
                        Text('Recuperar senha', style: Tipo.w(22.25, 700)),
                        const SizedBox(height: 8.7),
                        Text(
                          'Informe o e-mail cadastrado e enviaremos um link para você criar uma nova senha',
                          style: Tipo.w(
                            15,
                            400,
                            cor: Cores.textoSecundario,
                            altura: 1.47,
                          ),
                        ),
                        const SizedBox(height: 28.7),
                        CampoComLabel(
                          label: 'E-mail',
                          campo: CampoTexto(
                            controller: viewModel.email,
                            validador: Validar.email,
                            teclado: TextInputType.emailAddress,
                            acao: TextInputAction.send,
                            aoEnviar: (_) => viewModel.enviar(),
                          ),
                        ),
                        if (viewModel.enviado) ...[
                          const SizedBox(height: 16),
                          Text(
                            'Se o e-mail estiver cadastrado, você vai receber o link em instantes.',
                            style: Tipo.w(
                              13,
                              500,
                              cor: Cores.textoSecundario,
                              altura: 1.4,
                            ),
                          ),
                        ],
                        if (viewModel.erro != null) ...[
                          const SizedBox(height: 16),
                          Text(
                            viewModel.erro!,
                            style: Tipo.w(13, 500, cor: Cores.vermelhoTexto),
                          ),
                        ],
                        const Spacer(),
                        BotaoPrimario(
                          'Enviar link',
                          onPressed: viewModel.enviar,
                          carregando: viewModel.carregando,
                        ),
                        const SizedBox(height: 10.7),
                        BotaoSecundario(
                          'Voltar ao login',
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                        const SizedBox(height: 31.5),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
