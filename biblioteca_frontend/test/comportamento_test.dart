import 'package:biblioteca_frontend/data/repositories/auth_repository.dart';
import 'package:biblioteca_frontend/data/repositories/sessao_repository.dart';
import 'package:biblioteca_frontend/data/services/api_client.dart';
import 'package:biblioteca_frontend/domain/models/usuario.dart';
import 'package:biblioteca_frontend/ui/auth/login/view_models/login_view_model.dart';
import 'package:biblioteca_frontend/ui/auth/login/widgets/login_screen.dart';
import 'package:biblioteca_frontend/ui/cliente/cliente_shell.dart';
import 'package:biblioteca_frontend/ui/bibliotecario/devolver/view_models/devolver_view_model.dart';
import 'package:biblioteca_frontend/ui/bibliotecario/devolver/widgets/devolver_screen.dart';
import 'package:biblioteca_frontend/ui/core/mascaras.dart';
import 'package:biblioteca_frontend/ui/core/sessao/sessao_view_model.dart';
import 'package:biblioteca_frontend/ui/core/widgets/campo.dart';
import 'package:biblioteca_frontend/ui/core/widgets/largura_maxima.dart';
import 'package:biblioteca_frontend/ui/core/validadores.dart';
import 'package:biblioteca_frontend/ui/core/widgets/shell_com_abas.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'telas/fakes.dart';

/// Conta quantas vezes o login foi chamado (para saber se o Form barrou o envio).
class _AuthContador extends AuthFake {
  int chamadas = 0;

  @override
  Future<Usuario> entrar(String email, String senha) async {
    chamadas++;
    return luis;
  }
}

void main() {
  group('Validar', () {
    test('e-mail', () {
      expect(Validar.email(''), 'Informe o e-mail');
      expect(Validar.email('luis'), 'E-mail inválido');
      expect(Validar.email('luis@email.com'), isNull);
    });

    test('ISBN-13 confere só o formato', () {
      expect(Validar.isbn('978-85-359-0277-8'), isNull);
      expect(Validar.isbn('978-85-359-0277-9'), isNull);
      expect(Validar.isbn('977-85-359-0277-8'), 'ISBN-13 inválido');
      expect(Validar.isbn('978-85-359'), 'ISBN-13 inválido');
    });

    test('CPF com dígitos verificadores', () {
      expect(Validar.cpf('529.982.247-25'), isNull);
      expect(Validar.cpf('529.982.247-26'), 'CPF inválido');
      expect(Validar.cpf('111.111.111-11'), 'CPF inválido');
    });

    test('senha nova', () {
      expect(Validar.senhaNova()('123'), 'Mínimo de 6 caracteres');
      expect(Validar.senhaNova(opcional: true)(''), isNull);
    });
  });

  group('Máscaras', () {
    test('CPF formata enquanto digita e corta no 11º dígito', () {
      expect(formatarCpf('529'), '529');
      expect(formatarCpf('5299'), '529.9');
      expect(formatarCpf('5299822'), '529.982.2');
      expect(formatarCpf('52998224725'), '529.982.247-25');
      expect(formatarCpf('5299822472599'), '529.982.247-25');
      expect(formatarCpf('abc529.98'), '529.98');
    });

    test('telefone: só números, fixo e celular', () {
      expect(formatarTelefone('1'), '(1');
      expect(formatarTelefone('11a9'), '(11) 9');
      expect(formatarTelefone('1133334444'), '(11) 3333-4444');
      expect(formatarTelefone('11987654321'), '(11) 98765-4321');
      expect(formatarTelefone('1198765432100'), '(11) 98765-4321');
    });

    testWidgets('campos com máscara recusam letras e passam do limite', (
      tester,
    ) async {
      final cpf = TextEditingController();
      final telefone = TextEditingController();
      final isbn = TextEditingController();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                CampoTexto(controller: cpf, formatadores: const [Mascara.cpf]),
                CampoTexto(
                  controller: telefone,
                  formatadores: const [Mascara.telefone],
                ),
                CampoTexto(controller: isbn, formatadores: mascaraIsbn),
              ],
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField).at(0), '52998224725999');
      await tester.enterText(find.byType(TextField).at(1), 'tel11987654321x');
      await tester.enterText(
        find.byType(TextField).at(2),
        'ISBN 978-85-359-0277-8-99',
      );
      expect(cpf.text, '529.982.247-25');
      expect(telefone.text, '(11) 98765-4321');
      expect(isbn.text, '978-85-359-0277-8');
    });
  });

  testWidgets('Login: o olho mostra e esconde a senha', (tester) async {
    final auth = AuthFake();
    final vm = LoginViewModel(auth: auth, sessao: SessaoViewModel(auth));
    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider.value(
          value: vm,
          child: LoginScreen(aoEsquecerSenha: () {}),
        ),
      ),
    );
    TextField senha() => tester.widget<TextField>(find.byType(TextField).at(1));
    expect(senha().obscureText, isTrue);
    await tester.tap(find.bySemanticsLabel('Mostrar senha'));
    await tester.pump();
    expect(senha().obscureText, isFalse);
    await tester.tap(find.bySemanticsLabel('Esconder senha'));
    await tester.pump();
    expect(senha().obscureText, isTrue);
  });

  testWidgets('Devolver: tocar no card pede confirmação e devolve', (
    tester,
  ) async {
    final repo = EmprestimoFake(
      ativos: emprestimosAtivosBiblioteca,
      devolucao: devolucaoDesign,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChangeNotifierProvider(
            create: (_) => DevolverViewModel(emprestimos: repo),
            child: const DevolverScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // Atrasado vem primeiro, com o status no card.
    expect(find.text('Atrasado · 4 dias'), findsOneWidget);
    expect(find.text('No prazo'), findsNWidgets(2));
    expect(find.text('Marina Costa'), findsOneWidget);

    // Cancelar no pop-up não devolve.
    await tester.tap(find.text('Dom Casmurro'));
    await tester.pumpAndSettle();
    expect(find.text('Confirmar devolução?'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(repo.devolvidos, isEmpty);

    await tester.tap(find.text('Dom Casmurro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();
    expect(repo.devolvidos, ['2210']);
    expect(find.text('Devolução registrada'), findsOneWidget);
    expect(find.text('No prazo'), findsOneWidget);
  });

  testWidgets('Devolver: botão confirma pelo código digitado', (tester) async {
    final repo = EmprestimoFake(devolucao: devolucaoDesign);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChangeNotifierProvider(
            create: (_) => DevolverViewModel(emprestimos: repo),
            child: const DevolverScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmar devolução'));
    await tester.pump();
    expect(find.text('Informe o código do exemplar'), findsOneWidget);
    expect(repo.devolvidos, isEmpty);

    await tester.enterText(find.byType(TextField), 'ab-1234');
    await tester.tap(find.text('Confirmar devolução'));
    await tester.pumpAndSettle();
    expect(repo.devolvidos, ['AB-1234']);
  });

  testWidgets('Telas largas: o app fica numa coluna de 600', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late double largura;
    await tester.pumpWidget(
      MaterialApp(
        builder: (_, child) => LarguraMaxima(child: child!),
        home: Builder(
          builder: (context) {
            largura = MediaQuery.sizeOf(context).width;
            return const Scaffold(body: SizedBox.expand(key: Key('tela')));
          },
        ),
      ),
    );
    expect(largura, 600);
    expect(tester.getSize(find.byKey(const Key('tela'))).width, 600);
  });

  testWidgets('Form do login barra o envio com campos inválidos', (
    tester,
  ) async {
    final auth = _AuthContador();
    final vm = LoginViewModel(auth: auth, sessao: SessaoViewModel(auth));
    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider.value(
          value: vm,
          child: LoginScreen(aoEsquecerSenha: () {}),
        ),
      ),
    );

    await tester.tap(find.text('Entrar'));
    await tester.pump();
    expect(find.text('Informe o e-mail'), findsOneWidget);
    expect(find.text('Informe a senha'), findsOneWidget);
    expect(auth.chamadas, 0);

    await tester.enterText(find.byType(TextField).at(0), 'luis@email.com');
    await tester.enterText(find.byType(TextField).at(1), '12345678');
    await tester.tap(find.text('Entrar'));
    await tester.pump();
    expect(find.text('Informe o e-mail'), findsNothing);
    expect(auth.chamadas, 1);
  });

  testWidgets('Abas: trocar pela barra e manter o estado de cada aba', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ShellComAbas(
          itens: itensCliente,
          recuoIndicador: 9,
          centroIcones: 22,
          abas: [
            for (final nome in ['Acervo', 'Reservas', 'Empréstimos', 'Conta'])
              (_) => _Contador(nome),
          ],
        ),
      ),
    );
    expect(find.text('Acervo: 0'), findsOneWidget);
    await tester.tap(find.text('Acervo: 0'));
    await tester.pump();
    expect(find.text('Acervo: 1'), findsOneWidget);

    await tester.tap(find.text('Reservas'));
    await tester.pumpAndSettle();
    expect(find.text('Reservas: 0'), findsOneWidget);

    // Voltou para o Acervo: o contador continua em 1 (aba mantida viva).
    await tester.tap(find.text('Acervo').last);
    await tester.pumpAndSettle();
    expect(find.text('Acervo: 1'), findsOneWidget);
  });

  group('Persistência da sessão (shared_preferences)', () {
    test('login salva; restaurar devolve o usuário e o token', () async {
      SharedPreferences.setMockInitialValues({});
      final api = ApiClient(
        baseUrl: 'http://api',
        cliente: MockClient(
          (_) async => http.Response(
            '{"access_token": "abc", "usuario": {"id": 1, "nome": "Luis", '
            '"email": "luis@email.com", "tipo": "cliente"}}',
            200,
          ),
        ),
      );
      await AuthRepositoryApi(
        api,
        SessaoRepositoryPrefs(),
      ).entrar('luis@email.com', '123456');

      // "Reabre o app": cliente de API novo, sem token.
      final novaApi = ApiClient(baseUrl: 'http://api');
      final auth = AuthRepositoryApi(novaApi, SessaoRepositoryPrefs());
      final usuario = await auth.restaurar();
      expect(usuario?.nome, 'Luis');
      expect(novaApi.token, 'abc');

      await auth.sair();
      expect(await auth.restaurar(), isNull);
      expect(novaApi.token, isNull);
    });

    test('token recusado pela API (401) encerra a sessão', () async {
      SharedPreferences.setMockInitialValues({});
      final api = ApiClient(
        baseUrl: 'http://api',
        cliente: MockClient((_) async => http.Response('{}', 401)),
      )..token = 'expirado';
      final sessao = SessaoViewModel(
        AuthRepositoryApi(api, SessaoRepositoryPrefs()),
      )..entrou(luis);
      api.aoExpirarSessao = sessao.sair;

      await expectLater(api.get('/livros'), throwsA(isA<ApiException>()));
      expect(sessao.usuario, isNull);
    });
  });
}

class _Contador extends StatefulWidget {
  const _Contador(this.nome);

  final String nome;

  @override
  State<_Contador> createState() => _ContadorState();
}

class _ContadorState extends State<_Contador> {
  int _n = 0;

  @override
  Widget build(BuildContext context) => Center(
    child: TextButton(
      onPressed: () => setState(() => _n++),
      child: Text('${widget.nome}: $_n'),
    ),
  );
}
