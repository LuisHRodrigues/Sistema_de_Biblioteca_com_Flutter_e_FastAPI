import 'datas.dart';

enum StatusReserva {
  ativa,
  notificada,
  atendida,
  cancelada;

  bool get emAberto => this == ativa || this == notificada;

  static StatusReserva daApi(String valor) => values.byName(valor);
}

class Reserva {
  const Reserva({
    required this.id,
    required this.isbn,
    required this.dataReserva,
    required this.status,
    required this.titulo,
    required this.autor,
    required this.clienteNome,
    this.posicao,
    this.capaUrl,
  });

  final int id;
  final String isbn;
  final DateTime dataReserva;
  final StatusReserva status;
  final int? posicao;
  final String titulo;
  final String autor;
  final String clienteNome;
  final String? capaUrl;

  /// A API manda a reserva aninhada, com posição e título ao lado.
  factory Reserva.fromJson(Map<String, dynamic> json) {
    final r = json['reserva'] as Map<String, dynamic>;
    return Reserva(
      id: r['id'] as int,
      isbn: r['isbn'] as String,
      dataReserva: lerData(r['data_reserva'] as String),
      status: StatusReserva.daApi(r['status'] as String),
      posicao: json['posicao'] as int?,
      titulo: (json['titulo'] ?? '') as String,
      autor: (json['autor'] ?? '') as String,
      clienteNome: (json['cliente_nome'] ?? '') as String,
      capaUrl: json['capa_url'] as String?,
    );
  }
}
