import 'package:biblioteca_frontend/data/repositories/acervo_repository.dart';
import 'package:biblioteca_frontend/data/repositories/auth_repository.dart';
import 'package:biblioteca_frontend/data/repositories/cliente_repository.dart';
import 'package:biblioteca_frontend/data/repositories/emprestimo_repository.dart';
import 'package:biblioteca_frontend/data/repositories/multa_repository.dart';
import 'package:biblioteca_frontend/data/repositories/reserva_repository.dart';
import 'package:biblioteca_frontend/domain/models/cliente_resumo.dart';
import 'package:biblioteca_frontend/domain/models/devolucao.dart';
import 'package:biblioteca_frontend/domain/models/emprestimo.dart';
import 'package:biblioteca_frontend/domain/models/exemplar.dart';
import 'package:biblioteca_frontend/domain/models/livro.dart';
import 'package:biblioteca_frontend/domain/models/multa.dart';
import 'package:biblioteca_frontend/domain/models/painel.dart';
import 'package:biblioteca_frontend/domain/models/regras.dart';
import 'package:biblioteca_frontend/domain/models/reserva.dart';
import 'package:biblioteca_frontend/domain/models/usuario.dart';

const luis = Usuario(
  id: 1,
  nome: 'Luis Henrique',
  email: 'luis@email.com',
  tipo: TipoUsuario.cliente,
);
const ana = Usuario(
  id: 2,
  nome: 'Ana',
  email: 'ana@biblioteca.com',
  tipo: TipoUsuario.bibliotecario,
  matricula: '0231',
);

class AuthFake implements AuthRepository {
  @override
  Future<Usuario> entrar(String email, String senha) async => luis;

  @override
  Future<void> recuperarSenha(String email) async {}

  @override
  Future<Usuario?> restaurar() async => null;

  @override
  Future<void> sair() async {}
}

// ---- Acervo (dados iguais aos do design) ----------------------------------

const livrosDesign = [
  Livro(
    isbn: '9788535902778',
    isbnFormatado: '978-85-359-0277-8',
    titulo: 'Dom Casmurro',
    autor: 'Machado de Assis',
    editora: 'Companhia das Letras',
    ano: 1899,
    totalExemplares: 4,
    exemplaresDisponiveis: 2,
  ),
  Livro(
    isbn: '9788501000000',
    isbnFormatado: '978-85-01-00000-0',
    titulo: 'Vidas Secas',
    autor: 'Graciliano Ramos',
    editora: '[EDITORA]',
    ano: 1938,
    totalExemplares: 2,
    exemplaresDisponiveis: 0,
    reservasNaFila: 2,
  ),
  Livro(
    isbn: '9788508000001',
    isbnFormatado: '978-85-08-00000-1',
    titulo: 'O Cortiço',
    autor: 'Aluísio Azevedo',
    editora: 'Ática',
    ano: 1890,
    totalExemplares: 2,
    exemplaresDisponiveis: 1,
  ),
  Livro(
    isbn: '9788532500002',
    isbnFormatado: '978-85-325-0000-2',
    titulo: 'A Hora da Estrela',
    autor: 'Clarice Lispector',
    editora: 'Rocco',
    ano: 1977,
    totalExemplares: 3,
    exemplaresDisponiveis: 3,
  ),
  Livro(
    isbn: '9788535900003',
    isbnFormatado: '978-85-359-0000-3',
    titulo: 'Grande Sertão: Veredas',
    autor: 'Guimarães Rosa',
    editora: 'Nova Fronteira',
    ano: 1956,
    totalExemplares: 1,
    exemplaresDisponiveis: 0,
  ),
];

class AcervoFake implements AcervoRepository {
  AcervoFake({this.exemplares = const {}});

  final Map<String, List<Exemplar>> exemplares;

  @override
  Future<List<Livro>> listarLivros({String? busca}) async => livrosDesign;

  @override
  Future<Livro> detalharLivro(String isbn) async =>
      livrosDesign.firstWhere((l) => l.isbn == isbn);

  @override
  Future<List<Exemplar>> listarExemplares(String isbn) async =>
      exemplares[isbn] ?? const [];

  @override
  Future<Livro> cadastrarLivro({
    required String isbn,
    required String titulo,
    required String autor,
    required String editora,
    required int ano,
  }) async => Livro(
    isbn: isbn,
    isbnFormatado: isbn,
    titulo: titulo,
    autor: autor,
    editora: editora,
    ano: ano,
  );

  @override
  Future<Exemplar> adicionarExemplar(
    String isbn, {
    String? codigo,
    String? localizacao,
  }) async => Exemplar(
    codigo: codigo ?? 'EX-0001',
    isbn: isbn,
    status: StatusExemplar.disponivel,
  );

  @override
  Future<Exemplar> atualizarExemplar(
    String codigo, {
    StatusExemplar? status,
    String? localizacao,
  }) async => Exemplar(
    codigo: codigo,
    isbn: '',
    status: status ?? StatusExemplar.disponivel,
  );

  @override
  Future<void> removerExemplar(String codigo) async {}

  @override
  Future<Exemplar> consultarExemplar(String codigo) async => const Exemplar(
    codigo: '2210',
    isbn: '9788535902778',
    status: StatusExemplar.disponivel,
    titulo: 'Dom Casmurro',
    autor: 'Machado de Assis',
  );
}

// ---- Reservas ---------------------------------------------------------------

class ReservaFake implements ReservaRepository {
  ReservaFake([this.reservas = const []]);

  final List<Reserva> reservas;

  @override
  Future<List<Reserva>> minhasReservas() async => reservas;

  @override
  Future<Reserva> reservar(String isbn) async => reservas.first;

  @override
  Future<void> cancelar(int id) async {}
}

final exemplaresVidasSecas = {
  '9788501000000': const [
    Exemplar(
      codigo: '1041',
      isbn: '9788501000000',
      status: StatusExemplar.emprestado,
    ),
    Exemplar(
      codigo: '1042',
      isbn: '9788501000000',
      status: StatusExemplar.emprestado,
    ),
  ],
};

final reservasDesign = [
  Reserva(
    id: 1,
    isbn: '9788508000001',
    dataReserva: DateTime(2026, 10, 2),
    status: StatusReserva.cancelada,
    titulo: 'O Cortiço',
    autor: 'Aluísio Azevedo',
    clienteNome: 'Luis Henrique',
  ),
  Reserva(
    id: 2,
    isbn: '9788501000000',
    dataReserva: DateTime(2026, 11, 24),
    status: StatusReserva.ativa,
    posicao: 2,
    titulo: 'Vidas Secas',
    autor: 'Graciliano Ramos',
    clienteNome: 'Luis Henrique',
  ),
  Reserva(
    id: 3,
    isbn: '9788535900003',
    dataReserva: DateTime(2026, 11, 27),
    status: StatusReserva.ativa,
    posicao: 1,
    titulo: 'Grande Sertão: Veredas',
    autor: 'Guimarães Rosa',
    clienteNome: 'Luis Henrique',
  ),
];

// ---- Empréstimos ------------------------------------------------------------

Emprestimo emprestimo({
  required int id,
  required String titulo,
  required String codigo,
  required DateTime inicio,
  required DateTime prevista,
  DateTime? devolucao,
  int atraso = 0,
  String cliente = 'Luis Henrique',
  bool temFila = false,
}) => Emprestimo(
  id: id,
  clienteId: 1,
  exemplarCodigo: codigo,
  isbn: '',
  dataEmprestimo: inicio,
  dataPrevista: prevista,
  dataDevolucao: devolucao,
  renovacoes: 0,
  diasAtraso: atraso,
  titulo: titulo,
  autor: '',
  clienteNome: cliente,
  temFila: temFila,
);

/// Empréstimos ativos da biblioteca (lista da tela Devolver).
final emprestimosAtivosBiblioteca = [
  emprestimo(
    id: 30,
    titulo: 'A Hora da Estrela',
    codigo: '4415',
    inicio: DateTime(2026, 11, 12),
    prevista: DateTime(2026, 11, 26),
    atraso: 4,
    cliente: 'Marina Costa',
  ),
  emprestimo(
    id: 31,
    titulo: 'Dom Casmurro',
    codigo: '2210',
    inicio: DateTime(2026, 11, 20),
    prevista: DateTime(2026, 12, 4),
  ),
  emprestimo(
    id: 32,
    titulo: 'Grande Sertão: Veredas',
    codigo: '3307',
    inicio: DateTime(2026, 11, 25),
    prevista: DateTime(2026, 12, 9),
    cliente: 'Pedro Almeida',
  ),
];

final emprestimosAbertosDesign = [
  emprestimo(
    id: 10,
    titulo: 'Dom Casmurro',
    codigo: '2210',
    inicio: DateTime(2026, 11, 20),
    prevista: DateTime(2026, 12, 4),
  ),
  emprestimo(
    id: 11,
    titulo: 'A Hora da Estrela',
    codigo: '4415',
    inicio: DateTime(2026, 11, 12),
    prevista: DateTime(2026, 11, 26),
    atraso: 4,
  ),
];

class EmprestimoFake implements EmprestimoRepository {
  EmprestimoFake({
    this.meus = const [],
    this.ativos = const [],
    this.painelFake,
    this.devolucao,
  });

  final List<Emprestimo> meus;
  final List<Emprestimo> ativos;
  final devolvidos = <String>[];
  final Painel? painelFake;
  final Devolucao? devolucao;

  @override
  Future<List<Emprestimo>> meusEmprestimos({
    bool apenasAbertos = false,
  }) async => apenasAbertos ? meus.where((e) => e.aberto).toList() : meus;

  @override
  Future<List<Emprestimo>> abertos() async => [...ativos];

  @override
  Future<Emprestimo> renovar(int id) async => meus.first;

  @override
  Future<Emprestimo> realizar({
    required int clienteId,
    required String exemplarCodigo,
  }) async => meus.first;

  @override
  Future<Devolucao> devolverPorExemplar(String codigo) async {
    devolvidos.add(codigo);
    return devolucao!;
  }

  @override
  Future<Painel> painel() async => painelFake!;

  @override
  Future<Regras> regras() async => Regras.padrao;
}

// ---- Conta ------------------------------------------------------------------

class MultaFake implements MultaRepository {
  MultaFake(this.multas);

  final List<Multa> multas;

  @override
  Future<List<Multa>> minhasMultas({bool apenasPendentes = false}) async =>
      multas;
}

final historicoDesign = [
  emprestimo(
    id: 10,
    titulo: 'Dom Casmurro',
    codigo: '2210',
    inicio: DateTime(2026, 11, 20),
    prevista: DateTime(2026, 12, 4),
  ),
  emprestimo(
    id: 8,
    titulo: 'O Cortiço',
    codigo: '3307',
    inicio: DateTime(2026, 10, 1),
    prevista: DateTime(2026, 10, 15),
    devolucao: DateTime(2026, 10, 18),
  ),
  emprestimo(
    id: 6,
    titulo: 'Vidas Secas',
    codigo: '1041',
    inicio: DateTime(2026, 9, 2),
    prevista: DateTime(2026, 9, 16),
    devolucao: DateTime(2026, 9, 16),
  ),
  emprestimo(
    id: 4,
    titulo: 'Memórias Póstumas de Brás Cubas',
    codigo: '7001',
    inicio: DateTime(2026, 8, 5),
    prevista: DateTime(2026, 8, 19),
    devolucao: DateTime(2026, 8, 19),
  ),
];

// ---- Bibliotecário ----------------------------------------------------------

final painelDesign = Painel(
  emprestimosAtivos: 48,
  emAtraso: 5,
  reservasNaFila: 12,
  multasPendentes: 3,
  devolucoesHoje: [
    emprestimo(
      id: 20,
      titulo: 'Vidas Secas',
      codigo: '1041',
      inicio: DateTime(2026, 11, 13),
      prevista: DateTime(2026, 11, 27),
      cliente: 'Marina Souza',
      temFila: true,
    ),
    emprestimo(
      id: 21,
      titulo: 'O Cortiço',
      codigo: '3307',
      inicio: DateTime(2026, 11, 13),
      prevista: DateTime(2026, 11, 27),
      cliente: 'Pedro Lima',
    ),
    emprestimo(
      id: 22,
      titulo: 'Grande Sertão: Veredas',
      codigo: '5120',
      inicio: DateTime(2026, 11, 13),
      prevista: DateTime(2026, 11, 27),
      cliente: 'Carla Dias',
      temFila: true,
    ),
    emprestimo(
      id: 23,
      titulo: 'A Hora da Estrela',
      codigo: '4415',
      inicio: DateTime(2026, 11, 13),
      prevista: DateTime(2026, 11, 27),
      cliente: 'João Alves',
    ),
  ],
);

ClienteResumo resumo(
  int id,
  String nome,
  String email, {
  int ativos = 0,
  int atrasados = 0,
  int atraso = 0,
  int reservas = 0,
  int multas = 0,
  double total = 0,
}) => ClienteResumo(
  cliente: Usuario(id: id, nome: nome, email: email, tipo: TipoUsuario.cliente),
  emprestimosAtivos: ativos,
  emprestimosAtrasados: atrasados,
  maiorAtrasoDias: atraso,
  reservasAtivas: reservas,
  multasPendentes: multas,
  multasPendentesTotal: total,
);

final clientesDesign = [
  resumo(1, 'Marina Souza', 'marina@email.com', ativos: 1),
  resumo(2, 'Pedro Lima', 'pedro@email.com', multas: 1, total: 6),
  resumo(3, 'Carla Dias', 'carla@email.com', reservas: 1),
  resumo(4, 'João Alves', 'joao@email.com', ativos: 1, atrasados: 1, atraso: 4),
  resumo(5, 'Luis Henrique', 'luis@email.com', ativos: 2, multas: 1, total: 6),
];

class ClienteFake implements ClienteRepository {
  @override
  Future<List<ClienteResumo>> listar({String? busca}) async => clientesDesign;

  @override
  Future<void> criar({
    required String nome,
    required String email,
    required String senha,
    required String cpf,
    required String telefone,
  }) async {}

  @override
  Future<void> atualizar(
    int id, {
    String? nome,
    String? email,
    String? telefone,
    String? senha,
  }) async {}

  @override
  Future<void> remover(int id) async {}
}

final devolucaoDesign = Devolucao(
  emprestimo: emprestimo(
    id: 20,
    titulo: 'Vidas Secas',
    codigo: '1041',
    inicio: DateTime(2026, 11, 13),
    prevista: DateTime(2026, 11, 27),
    devolucao: DateTime(2026, 11, 30),
    atraso: 3,
    cliente: 'Marina Souza',
  ),
  multa: const Multa(
    id: 3,
    emprestimoId: 20,
    valor: 6,
    paga: false,
    titulo: 'Vidas Secas',
    diasAtraso: 3,
  ),
  reservaNotificada: Reserva(
    id: 9,
    isbn: '9788501000000',
    dataReserva: DateTime(2026, 11, 20),
    status: StatusReserva.notificada,
    titulo: 'Vidas Secas',
    autor: '',
    clienteNome: 'Carla Dias',
  ),
);

final exemplaresDomCasmurro = {
  '9788535902778': [
    Exemplar(
      codigo: '2210',
      isbn: '9788535902778',
      status: StatusExemplar.emprestado,
      emprestimoAtual: EmprestimoAtual(
        emprestimoId: 1,
        clienteNome: 'Marina Souza',
        dataPrevista: DateTime(2026, 12, 14),
      ),
    ),
    const Exemplar(
      codigo: '2211',
      isbn: '9788535902778',
      status: StatusExemplar.disponivel,
      localizacao: 'Estante B3',
    ),
    const Exemplar(
      codigo: '2212',
      isbn: '9788535902778',
      status: StatusExemplar.disponivel,
      localizacao: 'Estante B3',
    ),
    const Exemplar(
      codigo: '2213',
      isbn: '9788535902778',
      status: StatusExemplar.indisponivel,
    ),
  ],
};
