import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../data/repositories/cliente_repository.dart';
import '../../../../data/services/api_client.dart';
import '../../../../domain/models/cliente_resumo.dart';

class ClientesViewModel extends ChangeNotifier {
  ClientesViewModel({required this._clientes});

  final ClienteRepository _clientes;
  final busca = TextEditingController();
  Timer? _espera;

  List<ClienteResumo> _lista = [];
  bool _carregando = false;
  String? _erro;

  List<ClienteResumo> get lista => _lista;
  bool get carregando => _carregando;
  String? get erro => _erro;

  Future<void> carregar() async {
    _carregando = true;
    _erro = null;
    notifyListeners();
    try {
      _lista = await _clientes.listar(busca: busca.text.trim());
    } on ApiException catch (e) {
      _erro = e.mensagem;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  void aoDigitar(String _) {
    _espera?.cancel();
    _espera = Timer(const Duration(milliseconds: 300), carregar);
  }

  @override
  void dispose() {
    _espera?.cancel();
    busca.dispose();
    super.dispose();
  }
}
