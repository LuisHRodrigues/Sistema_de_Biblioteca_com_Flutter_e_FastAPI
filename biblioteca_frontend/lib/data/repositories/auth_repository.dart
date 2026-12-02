import '../../domain/models/usuario.dart';
import '../services/api_client.dart';

abstract interface class AuthRepository {
  Future<Usuario> entrar(String email, String senha);
  Future<void> recuperarSenha(String email);
  void sair();
}

class AuthRepositoryApi implements AuthRepository {
  AuthRepositoryApi(this._api);

  final ApiClient _api;

  @override
  Future<Usuario> entrar(String email, String senha) async {
    final json = await _api.post('/auth/login', {
      'email': email.trim(),
      'senha': senha,
    }) as Map<String, dynamic>;
    _api.token = json['access_token'] as String;
    return Usuario.fromJson(json['usuario'] as Map<String, dynamic>);
  }

  @override
  Future<void> recuperarSenha(String email) =>
      _api.post('/auth/recuperar-senha', {'email': email.trim()});

  @override
  void sair() => _api.token = null;
}
