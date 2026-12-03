import '../../domain/models/devolucao.dart';
import '../../domain/models/emprestimo.dart';
import '../../domain/models/painel.dart';
import '../../domain/models/regras.dart';
import '../services/api_client.dart';

abstract interface class EmprestimoRepository {
  Future<List<Emprestimo>> meusEmprestimos({bool apenasAbertos = false});

  /// Todos os empréstimos ainda não devolvidos (só bibliotecário).
  Future<List<Emprestimo>> abertos();
  Future<Emprestimo> renovar(int id);
  Future<Emprestimo> realizar({
    required int clienteId,
    required String exemplarCodigo,
  });
  Future<Devolucao> devolverPorExemplar(String codigo);
  Future<Painel> painel();
  Future<Regras> regras();
}

class EmprestimoRepositoryApi implements EmprestimoRepository {
  EmprestimoRepositoryApi(this._api);

  final ApiClient _api;
  Regras? _regras;

  @override
  Future<List<Emprestimo>> meusEmprestimos({bool apenasAbertos = false}) async {
    final lista = await _api.get(
      '/me/emprestimos',
      query: {'abertos': apenasAbertos ? 'true' : null},
    ) as List;
    return [
      for (final j in lista) Emprestimo.fromJson(j as Map<String, dynamic>),
    ];
  }

  @override
  Future<List<Emprestimo>> abertos() async {
    final lista =
        await _api.get('/emprestimos', query: {'abertos': 'true'}) as List;
    return [
      for (final j in lista) Emprestimo.fromJson(j as Map<String, dynamic>),
    ];
  }

  @override
  Future<Emprestimo> renovar(int id) async => Emprestimo.fromJson(
    await _api.patch('/emprestimos/$id/renovar') as Map<String, dynamic>,
  );

  @override
  Future<Emprestimo> realizar({
    required int clienteId,
    required String exemplarCodigo,
  }) async => Emprestimo.fromJson(
    await _api.post('/emprestimos', {
      'cliente_id': clienteId,
      'exemplar_codigo': exemplarCodigo,
    }) as Map<String, dynamic>,
  );

  @override
  Future<Devolucao> devolverPorExemplar(String codigo) async =>
      Devolucao.fromJson(
        await _api.patch('/exemplares/$codigo/devolver')
            as Map<String, dynamic>,
      );

  @override
  Future<Painel> painel() async =>
      Painel.fromJson(await _api.get('/painel') as Map<String, dynamic>);

  /// As regras quase nunca mudam: busca uma vez e guarda.
  @override
  Future<Regras> regras() async => _regras ??= Regras.fromJson(
    await _api.get('/config') as Map<String, dynamic>,
  );
}
