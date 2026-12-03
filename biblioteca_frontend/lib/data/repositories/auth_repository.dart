import '../../domain/models/usuario.dart';
import '../services/api_client.dart';
import 'sessao_repository.dart';

abstract interface class AuthRepository {
  Future<Usuario> entrar(String email, String senha);
  Future<void> recuperarSenha(String email);

  /// Volta a sessão guardada no aparelho (null se ninguém estava logado).
  Future<Usuario?> restaurar();
  Future<void> sair();
}

class AuthRepositoryApi implements AuthRepository {
  AuthRepositoryApi(this._api, this._sessoes);

  final ApiClient _api;
  final SessaoRepository _sessoes;

  @override
  Future<Usuario> entrar(String email, String senha) async {
    final json = await _api.post('/auth/login', {
      'email': email.trim(),
      'senha': senha,
    }) as Map<String, dynamic>;
    final token = json['access_token'] as String;
    final usuario = Usuario.fromJson(json['usuario'] as Map<String, dynamic>);
    _api.token = token;
    await _sessoes.salvar(SessaoSalva(token: token, usuario: usuario));
    return usuario;
  }

  @override
  Future<void> recuperarSenha(String email) =>
      _api.post('/auth/recuperar-senha', {'email': email.trim()});

  @override
  Future<Usuario?> restaurar() async {
    final sessao = await _sessoes.carregar();
    if (sessao == null) return null;
    _api.token = sessao.token;
    return sessao.usuario;
  }

  @override
  Future<void> sair() async {
    _api.token = null;
    await _sessoes.limpar();
  }
}
