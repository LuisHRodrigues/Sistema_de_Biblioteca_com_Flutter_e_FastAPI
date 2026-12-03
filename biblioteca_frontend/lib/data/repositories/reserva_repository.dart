import '../../domain/models/reserva.dart';
import '../services/api_client.dart';

abstract interface class ReservaRepository {
  Future<List<Reserva>> minhasReservas();
  Future<Reserva> reservar(String isbn);
  Future<void> cancelar(int id);
}

class ReservaRepositoryApi implements ReservaRepository {
  ReservaRepositoryApi(this._api);

  final ApiClient _api;

  @override
  Future<List<Reserva>> minhasReservas() async {
    final lista = await _api.get('/me/reservas') as List;
    return [for (final j in lista) Reserva.fromJson(j as Map<String, dynamic>)];
  }

  @override
  Future<Reserva> reservar(String isbn) async => Reserva.fromJson(
    await _api.post('/reservas', {'isbn': isbn}) as Map<String, dynamic>,
  );

  @override
  Future<void> cancelar(int id) => _api.patch('/reservas/$id/cancelar');
}
