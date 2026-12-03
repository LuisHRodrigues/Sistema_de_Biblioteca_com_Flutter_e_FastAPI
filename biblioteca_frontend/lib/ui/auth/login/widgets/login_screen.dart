import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/cores.dart';
import '../../../core/theme/tipografia.dart';
import '../../../core/widgets/botoes.dart';
import '../../../core/widgets/campo.dart';
import '../../../core/widgets/logo.dart';
import '../../../core/validadores.dart';
import '../view_models/login_view_model.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key, required this.aoEsquecerSenha});

  final VoidCallback aoEsquecerSenha;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<LoginViewModel>(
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
                        const SizedBox(height: 72),
                        const LogoBiblioteca(),
                        const SizedBox(height: 14.7),
                        Text('Biblioteca', style: Tipo.tituloLogin),
                        const SizedBox(height: 5),
                        Text(
                          'Entre com seu e-mail e senha para acessar o acervo',
                          style: Tipo.w(
                            15,
                            400,
                            cor: Cores.textoSecundario,
                            altura: 1.47,
                          ),
                        ),
                        const SizedBox(height: 32.9),
                        CampoComLabel(
                          label: 'E-mail',
                          campo: CampoTexto(
                            controller: viewModel.email,
                            validador: Validar.email,
                            teclado: TextInputType.emailAddress,
                            acao: TextInputAction.next,
                          ),
                        ),
                        const SizedBox(height: 19.6),
                        CampoComLabel(
                          label: 'Senha',
                          campo: CampoTexto(
                            controller: viewModel.senha,
                            validador: Validar.senhaLogin,
                            senha: !viewModel.senhaVisivel,
                            sufixo: _BotaoVerSenha(
                              visivel: viewModel.senhaVisivel,
                              onPressed: viewModel.alternarSenhaVisivel,
                            ),
                            acao: TextInputAction.done,
                            aoEnviar: (_) => viewModel.entrar(),
                          ),
                        ),
                        const SizedBox(height: 21.4),
                        Align(
                          alignment: Alignment.centerRight,
                          child: BotaoTexto(
                            'Esqueci minha senha',
                            onPressed: aoEsquecerSenha,
                            estilo: Tipo.link,
                          ),
                        ),
                        if (viewModel.erro != null) ...[
                          const SizedBox(height: 16),
                          Text(
                            viewModel.erro!,
                            style: Tipo.w(13, 500, cor: Cores.vermelhoTexto),
                          ),
                        ],
                        const Spacer(),
                        BotaoPrimario(
                          'Entrar',
                          onPressed: viewModel.entrar,
                          carregando: viewModel.carregando,
                        ),
                        const SizedBox(height: 10.1),
                        SizedBox(
                          width: double.infinity,
                          child: Text(
                            'O app abre a área do cliente ou do bibliotecário conforme o seu tipo de usuário',
                            textAlign: TextAlign.center,
                            style: Tipo.w(
                              13,
                              400,
                              cor: Cores.textoSecundario,
                              altura: 1.363,
                            ),
                          ),
                        ),
                        const SizedBox(height: 32.7),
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

/// Olho no fim do campo de senha: mostra ou esconde o que foi digitado.
class _BotaoVerSenha extends StatelessWidget {
  const _BotaoVerSenha({required this.visivel, required this.onPressed});

  final bool visivel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: visivel ? 'Esconder senha' : 'Mostrar senha',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Icon(
            visivel ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            size: 20,
            color: Cores.iconeInativo,
          ),
        ),
      ),
    );
  }
}
