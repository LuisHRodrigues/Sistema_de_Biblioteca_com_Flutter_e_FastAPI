import '../../domain/models/multa.dart';
import '../services/api_client.dart';

abstract interface class MultaRepository {
  Future<List<Multa>> minhasMultas({bool apenasPendentes = false});
}

class MultaRepositoryApi implements MultaRepository {
  MultaRepositoryApi(this._api);

  final ApiClient _api;

  @override
  Future<List<Multa>> minhasMultas({bool apenasPendentes = false}) async {
    final lista = await _api.get(
      '/me/multas',
      query: {'pendentes': apenasPendentes ? 'true' : null},
    ) as List;
    return [for (final j in lista) Multa.fromJson(j as Map<String, dynamic>)];
  }
}
