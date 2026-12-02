import 'emprestimo.dart';
import 'multa.dart';
import 'reserva.dart';

class Devolucao {
  const Devolucao({
    required this.emprestimo,
    this.multa,
    this.reservaNotificada,
  });

  final Emprestimo emprestimo;
  final Multa? multa;
  final Reserva? reservaNotificada;

  factory Devolucao.fromJson(Map<String, dynamic> json) => Devolucao(
    emprestimo: Emprestimo.fromJson(json['emprestimo'] as Map<String, dynamic>),
    multa: json['multa'] == null
        ? null
        : Multa.fromJson(json['multa'] as Map<String, dynamic>),
    reservaNotificada: json['reserva_notificada'] == null
        ? null
        : Reserva.fromJson(json['reserva_notificada'] as Map<String, dynamic>),
  );
}
