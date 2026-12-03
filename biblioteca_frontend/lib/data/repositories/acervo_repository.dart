import '../../domain/models/exemplar.dart';
import '../../domain/models/livro.dart';
import '../services/api_client.dart';

abstract interface class AcervoRepository {
  Future<List<Livro>> listarLivros({String? busca});
  Future<Livro> detalharLivro(String isbn);
  Future<List<Exemplar>> listarExemplares(String isbn);
  Future<Livro> cadastrarLivro({
    required String isbn,
    required String titulo,
    required String autor,
    required String editora,
    required int ano,
  });
  Future<Exemplar> adicionarExemplar(
    String isbn, {
    String? codigo,
    String? localizacao,
  });
  Future<Exemplar> atualizarExemplar(
    String codigo, {
    StatusExemplar? status,
    String? localizacao,
  });
  Future<void> removerExemplar(String codigo);
  Future<Exemplar> consultarExemplar(String codigo);
}

class AcervoRepositoryApi implements AcervoRepository {
  AcervoRepositoryApi(this._api);

  final ApiClient _api;

  @override
  Future<List<Livro>> listarLivros({String? busca}) async {
    final lista = await _api.get('/livros', query: {'busca': busca}) as List;
    return [for (final j in lista) Livro.fromJson(j as Map<String, dynamic>)];
  }

  @override
  Future<Livro> detalharLivro(String isbn) async =>
      Livro.fromJson(await _api.get('/livros/$isbn') as Map<String, dynamic>);

  @override
  Future<List<Exemplar>> listarExemplares(String isbn) async {
    final lista = await _api.get('/livros/$isbn/exemplares') as List;
    return [
      for (final j in lista) Exemplar.fromJson(j as Map<String, dynamic>),
    ];
  }

  @override
  Future<Livro> cadastrarLivro({
    required String isbn,
    required String titulo,
    required String autor,
    required String editora,
    required int ano,
  }) async => Livro.fromJson(
    await _api.post('/livros', {
      'isbn': isbn,
      'titulo': titulo,
      'autor': autor,
      'editora': editora,
      'ano': ano,
    }) as Map<String, dynamic>,
  );

  @override
  Future<Exemplar> adicionarExemplar(
    String isbn, {
    String? codigo,
    String? localizacao,
  }) async => Exemplar.fromJson(
    await _api.post('/livros/$isbn/exemplares', {
      if (codigo != null && codigo.isNotEmpty) 'codigo': codigo,
      if (localizacao != null && localizacao.isNotEmpty)
        'localizacao': localizacao,
    }) as Map<String, dynamic>,
  );

  @override
  Future<Exemplar> atualizarExemplar(
    String codigo, {
    StatusExemplar? status,
    String? localizacao,
  }) async => Exemplar.fromJson(
    await _api.patch('/exemplares/$codigo', {
      if (status != null) 'status': status.valorApi,
      'localizacao': ?localizacao,
    }) as Map<String, dynamic>,
  );

  @override
  Future<void> removerExemplar(String codigo) =>
      _api.delete('/exemplares/$codigo');

  @override
  Future<Exemplar> consultarExemplar(String codigo) async => Exemplar.fromJson(
    await _api.get('/exemplares/$codigo') as Map<String, dynamic>,
  );
}
