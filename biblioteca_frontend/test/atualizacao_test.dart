import 'dart:convert';

import 'package:biblioteca_frontend/data/repositories/emprestimo_repository.dart';
import 'package:biblioteca_frontend/data/services/api_client.dart';
import 'package:biblioteca_frontend/ui/bibliotecario/devolver/view_models/devolver_view_model.dart';
import 'package:biblioteca_frontend/ui/bibliotecario/inicio/view_models/inicio_view_model.dart';
import 'package:biblioteca_frontend/ui/core/sessao/sessao_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'telas/fakes.dart';

/// "Servidor" em memória: guarda os empréstimos abertos e conta as chamadas.
class _Servidor {
  final abertos = <Map<String, dynamic>>[];
  final chamadas = <String>[];

  Map<String, dynamic> _emprestimo(int id, String codigo) => {
    'id': id,
    'cliente_id': 1,
    'exemplar_codigo': codigo,
    'isbn': '9788535902778',
    'data_emprestimo': '2026-12-02',
    'data_prevista': '2026-12-16',
    'data_devolucao': null,
    'renovacoes': 0,
    'dias_atraso': 0,
    'titulo': 'Dom Casmurro',
    'autor': 'Machado de Assis',
    'cliente_nome': 'Luis Henrique',
  };

  late final cliente = MockClient((r) async {
    chamadas.add('${r.method} ${r.url.path}');
    switch ((r.method, r.url.path)) {
      case ('GET', '/emprestimos'):
        return http.Response(jsonEncode(abertos), 200);
      case ('GET', '/painel'):
        return http.Response(
          jsonEncode({
            'emprestimos_ativos': abertos.length,
            'em_atraso': 0,
            'reservas_na_fila': 0,
            'multas_pendentes': 0,
            'devolucoes_hoje': <Object>[],
          }),
          200,
        );
      case ('POST', '/emprestimos'):
        final corpo = jsonDecode(r.body) as Map<String, dynamic>;
        final novo = _emprestimo(
          abertos.length + 1,
          corpo['exemplar_codigo'] as String,
        );
        abertos.add(novo);
        return http.Response(jsonEncode(novo), 201);
      case ('POST', '/auth/login'):
        return http.Response('{}', 200);
      default:
        return http.Response('{"detail": "nao encontrado"}', 404);
    }
  });
}

void main() {
  testWidgets(
    'empréstimo novo aparece no Devolver e no Início sem recarregar',
    (tester) async {
      final servidor = _Servidor();
      final api = ApiClient(baseUrl: 'http://api', cliente: servidor.cliente);
      final repo = EmprestimoRepositoryApi(api);

      // Abas abertas e já carregadas, como no app.
      final devolver = DevolverViewModel(emprestimos: repo, avisos: api.avisos);
      final inicio = InicioViewModel(
        sessao: SessaoViewModel(AuthFake()),
        emprestimos: repo,
        avisos: api.avisos,
      );
      await devolver.carregar();
      await inicio.carregar();
      expect(devolver.ativos, isEmpty);

      // A aba Emprestar registra um empréstimo.
      await repo.realizar(clienteId: 1, exemplarCodigo: 'AB-1234');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();

      expect(devolver.ativos.map((e) => e.exemplarCodigo), ['AB-1234']);
      expect(inicio.painel?.emprestimosAtivos, 1);

      devolver.dispose();
      inicio.dispose();
    },
  );

  testWidgets('vários avisos seguidos viram uma recarga só', (tester) async {
    final servidor = _Servidor();
    final api = ApiClient(baseUrl: 'http://api', cliente: servidor.cliente);
    final repo = EmprestimoRepositoryApi(api);
    final devolver = DevolverViewModel(emprestimos: repo, avisos: api.avisos);

    for (final codigo in ['A-1', 'A-2', 'A-3']) {
      await repo.realizar(clienteId: 1, exemplarCodigo: codigo);
    }
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(
      servidor.chamadas.where((c) => c == 'GET /emprestimos'),
      hasLength(1),
    );
    expect(devolver.ativos, hasLength(3));
    devolver.dispose();
  });

  test(
    'só alterações que deram certo avisam (não GET, login ou erro)',
    () async {
      final servidor = _Servidor();
      final api = ApiClient(baseUrl: 'http://api', cliente: servidor.cliente);
      var avisos = 0;
      final inscricao = api.avisos.stream.listen((_) => avisos++);

      await api.get('/emprestimos');
      await api.post('/auth/login', {});
      await expectLater(api.patch('/nao-existe'), throwsA(isA<ApiException>()));
      await Future<void>.delayed(Duration.zero);
      expect(avisos, 0);

      await api.post('/emprestimos', {'cliente_id': 1, 'exemplar_codigo': 'X'});
      await Future<void>.delayed(Duration.zero);
      expect(avisos, 1);
      await inscricao.cancel();
    },
  );
}
