import 'dart:convert';

import 'package:http/http.dart' as http;

import 'aviso_de_mudancas.dart';

/// Erro devolvido pela API. `codigo` vem de {"detail": {"codigo": ...}}.
class ApiException implements Exception {
  const ApiException(this.status, this.codigo, this.mensagem);

  final int status;
  final String codigo;
  final String mensagem;

  @override
  String toString() => 'ApiException($status, $codigo): $mensagem';
}

/// Cliente HTTP da API: põe o token nas requisições e converte erros em [ApiException].
class ApiClient {
  ApiClient({
    required this.baseUrl,
    http.Client? cliente,
    AvisoDeMudancas? avisos,
  }) : _http = cliente ?? http.Client(),
       avisos = avisos ?? AvisoDeMudancas();

  final String baseUrl;
  final http.Client _http;

  /// Recebe um aviso a cada alteração feita com sucesso (ver [_enviar]).
  final AvisoDeMudancas avisos;
  String? token;

  /// Chamado quando a API recusa o token (expirado ou inválido).
  void Function()? aoExpirarSessao;

  Map<String, String> get _cabecalhos => {
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  Uri _uri(String caminho, [Map<String, String?>? query]) {
    final limpa = {
      for (final e in (query ?? const <String, String?>{}).entries)
        if (e.value != null && e.value!.isNotEmpty) e.key: e.value!,
    };
    return Uri.parse('$baseUrl$caminho')
        .replace(queryParameters: limpa.isEmpty ? null : limpa);
  }

  Future<dynamic> get(String caminho, {Map<String, String?>? query}) => _enviar(
    () => _http.get(_uri(caminho, query), headers: _cabecalhos),
    altera: false,
  );

  Future<dynamic> post(String caminho, [Object? corpo]) => _enviar(
    () => _http.post(
      _uri(caminho),
      headers: _cabecalhos,
      body: jsonEncode(corpo ?? {}),
    ),
    altera: _alteraDados(caminho),
  );

  Future<dynamic> patch(String caminho, [Object? corpo]) => _enviar(
    () => _http.patch(
      _uri(caminho),
      headers: _cabecalhos,
      body: jsonEncode(corpo ?? {}),
    ),
    altera: _alteraDados(caminho),
  );

  Future<dynamic> delete(String caminho) => _enviar(
    () => _http.delete(_uri(caminho), headers: _cabecalhos),
    altera: _alteraDados(caminho),
  );

  /// POST, PATCH e DELETE mudam dados, menos login e recuperação de senha.
  static bool _alteraDados(String caminho) => !caminho.startsWith('/auth/');

  /// [altera]: se der certo, avisa as telas abertas ([avisos]).
  Future<dynamic> _enviar(
    Future<http.Response> Function() requisicao, {
    required bool altera,
  }) async {
    final http.Response resposta;
    try {
      resposta = await requisicao();
    } on Exception {
      throw const ApiException(
        0,
        'sem_conexao',
        'Não foi possível conectar ao servidor',
      );
    }
    final texto = utf8.decode(resposta.bodyBytes);
    final corpo = texto.isEmpty ? null : jsonDecode(texto);
    if (resposta.statusCode >= 200 && resposta.statusCode < 300) {
      if (altera) avisos.avisar();
      return corpo;
    }
    if (resposta.statusCode == 401 && token != null) aoExpirarSessao?.call();
    throw _erro(resposta.statusCode, corpo);
  }

  ApiException _erro(int status, Object? corpo) {
    final detalhe = corpo is Map ? corpo['detail'] : null;
    if (detalhe is Map) {
      return ApiException(
        status,
        '${detalhe['codigo']}',
        '${detalhe['mensagem']}',
      );
    }
    if (detalhe is List && detalhe.isNotEmpty) {
      // Erro de validação do FastAPI: lista de campos com problema.
      final primeiro = detalhe.first as Map;
      final campo = (primeiro['loc'] as List?)?.last;
      return ApiException(
        status,
        'validacao',
        campo == null ? '${primeiro['msg']}' : '$campo: ${primeiro['msg']}',
      );
    }
    return ApiException(status, 'erro', 'Erro inesperado ($status)');
  }
}
