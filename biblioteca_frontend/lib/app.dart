import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/repositories/acervo_repository.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/cliente_repository.dart';
import 'data/repositories/emprestimo_repository.dart';
import 'data/repositories/multa_repository.dart';
import 'data/repositories/reserva_repository.dart';
import 'data/repositories/sessao_repository.dart';
import 'data/services/api_client.dart';
import 'data/services/aviso_de_mudancas.dart';
import 'domain/models/usuario.dart';
import 'ui/auth/login/view_models/login_view_model.dart';
import 'ui/auth/login/widgets/login_screen.dart';
import 'ui/auth/recuperar_senha/view_models/recuperar_senha_view_model.dart';
import 'ui/auth/recuperar_senha/widgets/recuperar_senha_screen.dart';
import 'ui/bibliotecario/bibliotecario_shell.dart';
import 'ui/cliente/cliente_shell.dart';
import 'ui/core/sessao/sessao_view_model.dart';
import 'ui/core/theme/tema.dart';
import 'ui/core/transicoes.dart';
import 'ui/core/widgets/largura_maxima.dart';

/// Monta as dependências (camada de dados) e o app.
class BibliotecaApp extends StatelessWidget {
  const BibliotecaApp({super.key, required this.api});

  final ApiClient api;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Avisa as telas abertas quando algo muda, para recarregarem sozinhas.
        Provider<AvisoDeMudancas>.value(value: api.avisos),
        Provider<SessaoRepository>(create: (_) => SessaoRepositoryPrefs()),
        Provider<AuthRepository>(
          create: (ctx) => AuthRepositoryApi(api, ctx.read<SessaoRepository>()),
        ),
        Provider<AcervoRepository>(create: (_) => AcervoRepositoryApi(api)),
        Provider<EmprestimoRepository>(
          create: (_) => EmprestimoRepositoryApi(api),
        ),
        Provider<ReservaRepository>(create: (_) => ReservaRepositoryApi(api)),
        Provider<MultaRepository>(create: (_) => MultaRepositoryApi(api)),
        Provider<ClienteRepository>(create: (_) => ClienteRepositoryApi(api)),
        ChangeNotifierProvider(
          // Abre já logado se houver sessão salva no aparelho.
          create: (ctx) {
            final sessao = SessaoViewModel(ctx.read<AuthRepository>());
            // Token expirado: volta para o login.
            api.aoExpirarSessao = sessao.sair;
            return sessao..restaurar();
          },
          lazy: false,
        ),
      ],
      child: MaterialApp(
        title: 'Biblioteca',
        debugShowCheckedModeBanner: false,
        theme: criarTema(),
        // Em telas largas (tablet, navegador), o app fica numa coluna central.
        builder: (context, child) => LarguraMaxima(child: child!),
        home: const _Raiz(),
      ),
    );
  }
}

/// Mostra o login ou a área certa conforme o tipo do usuário logado.
class _Raiz extends StatelessWidget {
  const _Raiz();

  @override
  Widget build(BuildContext context) {
    final sessao = context.watch<SessaoViewModel>();
    final Widget tela;
    if (sessao.restaurando) {
      tela = const Scaffold(key: ValueKey('restaurando'));
    } else {
      tela = _area(sessao.usuario?.tipo);
    }
    // Entrar e sair da conta: a área nova aparece com fade e zoom.
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 380),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: transicaoDeSessao,
      child: KeyedSubtree(
        key: ValueKey(
          sessao.restaurando ? 'restaurando' : sessao.usuario?.tipo,
        ),
        child: tela,
      ),
    );
  }

  Widget _area(TipoUsuario? tipo) {
    return switch (tipo) {
      null => ChangeNotifierProvider(
        create: (ctx) => LoginViewModel(
          auth: ctx.read<AuthRepository>(),
          sessao: ctx.read<SessaoViewModel>(),
        ),
        builder: (ctx, _) => LoginScreen(
          aoEsquecerSenha: () => Navigator.of(ctx).push(
            RotaEscolha<void>(
              builder: (_) => ChangeNotifierProvider(
                create: (c) =>
                    RecuperarSenhaViewModel(auth: c.read<AuthRepository>()),
                child: const RecuperarSenhaScreen(),
              ),
            ),
          ),
        ),
      ),
      TipoUsuario.cliente => const ClienteShell(),
      TipoUsuario.bibliotecario => const BibliotecarioShell(),
    };
  }
}
