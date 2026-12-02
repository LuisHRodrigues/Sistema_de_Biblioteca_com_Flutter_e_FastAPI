import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/usuario.dart';

/// Login guardado no aparelho: o token da API e os dados do usuário.
class SessaoSalva {
  const SessaoSalva({required this.token, required this.usuario});

  final String token;
  final Usuario usuario;
}

/// Persistência da sessão, para o app abrir já logado.
abstract interface class SessaoRepository {
  Future<SessaoSalva?> carregar();
  Future<void> salvar(SessaoSalva sessao);
  Future<void> limpar();
}

/// Guarda a sessão com shared_preferences (chave/valor no aparelho).
class SessaoRepositoryPrefs implements SessaoRepository {
  static const _chaveToken = 'sessao.token';
  static const _chaveUsuario = 'sessao.usuario';

  @override
  Future<SessaoSalva?> carregar() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_chaveToken);
    final usuario = prefs.getString(_chaveUsuario);
    if (token == null || usuario == null) return null;
    try {
      return SessaoSalva(
        token: token,
        usuario: Usuario.fromJson(jsonDecode(usuario) as Map<String, dynamic>),
      );
    } on Object {
      // Formato antigo ou corrompido: melhor pedir login de novo.
      await limpar();
      return null;
    }
  }

  @override
  Future<void> salvar(SessaoSalva sessao) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_chaveToken, sessao.token);
    await prefs.setString(_chaveUsuario, jsonEncode(sessao.usuario.toJson()));
  }

  @override
  Future<void> limpar() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_chaveToken);
    await prefs.remove(_chaveUsuario);
  }
}
