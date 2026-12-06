enum TipoUsuario { cliente, bibliotecario }

class Usuario {
  const Usuario({
    required this.id,
    required this.nome,
    required this.email,
    required this.tipo,
    this.cpf,
    this.telefone,
    this.matricula,
  });

  final int id;
  final String nome;
  final String email;
  final TipoUsuario tipo;
  final String? cpf;
  final String? telefone;
  final String? matricula;

  String get primeiroNome => nome.trim().split(RegExp(r'\s+')).first;

  /// Iniciais do primeiro e último nome: "Luis Henrique" -> "LH".
  String get iniciais {
    final partes = nome
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (partes.isEmpty) return '';
    if (partes.length == 1) return partes.first.substring(0, 1).toUpperCase();
    return (partes.first[0] + partes.last[0]).toUpperCase();
  }

  factory Usuario.fromJson(Map<String, dynamic> json) => Usuario(
    id: json['id'] as int,
    nome: json['nome'] as String,
    email: json['email'] as String,
    tipo: json['tipo'] == 'bibliotecario'
        ? TipoUsuario.bibliotecario
        : TipoUsuario.cliente,
    cpf: json['cpf'] as String?,
    telefone: json['telefone'] as String?,
    matricula: json['matricula'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'nome': nome,
    'email': email,
    'tipo': tipo.name,
    'cpf': cpf,
    'telefone': telefone,
    'matricula': matricula,
  };
}
