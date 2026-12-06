/// Lê as datas da API ("AAAA-MM-DD").
DateTime lerData(String valor) => DateTime.parse(valor);

DateTime? lerDataOpcional(Object? valor) =>
    valor == null ? null : DateTime.parse(valor as String);
