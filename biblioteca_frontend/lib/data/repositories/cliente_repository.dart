import '../../domain/models/cliente_resumo.dart';
import '../services/api_client.dart';

abstract interface class ClienteRepository {
  Future<List<ClienteResumo>> listar({String? busca});
  Future<void> criar({
    required String nome,
    required String email,
    required String senha,
    required String cpf,
    required String telefone,
  });
  Future<void> atualizar(
    int id, {
    String? nome,
    String? email,
    String? telefone,
    String? senha,
  });
  Future<void> remover(int id);
}

class ClienteRepositoryApi implements ClienteRepository {
  ClienteRepositoryApi(this._api);

  final ApiClient _api;

  @override
  Future<List<ClienteResumo>> listar({String? busca}) async {
    final lista = await _api.get('/clientes', query: {'busca': busca}) as List;
    return [
      for (final j in lista) ClienteResumo.fromJson(j as Map<String, dynamic>),
    ];
  }

  @override
  Future<void> criar({
    required String nome,
    required String email,
    required String senha,
    required String cpf,
    required String telefone,
  }) => _api.post('/clientes', {
    'nome': nome,
    'email': email,
    'senha': senha,
    'cpf': cpf,
    'telefone': telefone,
  });

  @override
  Future<void> atualizar(
    int id, {
    String? nome,
    String? email,
    String? telefone,
    String? senha,
  }) => _api.patch('/clientes/$id', {
    'nome': ?nome,
    'email': ?email,
    'telefone': ?telefone,
    if (senha != null && senha.isNotEmpty) 'senha': senha,
  });

  @override
  Future<void> remover(int id) => _api.delete('/clientes/$id');
}
