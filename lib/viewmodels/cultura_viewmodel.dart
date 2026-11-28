import 'package:flutter/foundation.dart';

import '../models/cultura.dart';
import '../services/irrigation_service.dart';

/// ViewModel das culturas: lista dinâmica, filtro de busca e cadastro.
class CulturaViewModel extends ChangeNotifier {
  final IrrigationService _service;
  CulturaViewModel(this._service);

  List<Cultura> _culturas = [];
  String _filtro = '';
  bool isLoading = false;
  String? erro;

  /// Lista exibida na tela, já filtrada pela busca.
  List<Cultura> get culturas {
    if (_filtro.isEmpty) return _culturas;
    return _culturas.where((c) => c.nome.toLowerCase().contains(_filtro.toLowerCase())).toList();
  }

  List<Cultura> get todas => _culturas;

  void filtrar(String texto) {
    _filtro = texto;
    notifyListeners();
  }

  Future<void> carregar() async {
    isLoading = true;
    erro = null;
    notifyListeners();
    try {
      _culturas = await _service.listarCulturas();
      _culturas.sort((a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()));
    } catch (e) {
      erro = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Retorna null em caso de sucesso, ou a mensagem de erro.
  Future<String?> adicionar(Cultura cultura) async {
    try {
      final criada = await _service.criarCultura(cultura);
      _culturas.add(criada);
      _culturas.sort((a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()));
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  bool nomeJaExiste(String nome) =>
      _culturas.any((c) => c.nome.toLowerCase() == nome.trim().toLowerCase());
}
