import 'package:flutter/foundation.dart';

import '../models/config_irrigacao.dart';
import '../services/irrigation_service.dart';

/// ViewModel da configuração de irrigação (leitura e atualização).
class ConfigViewModel extends ChangeNotifier {
  final IrrigationService _service;
  ConfigViewModel(this._service);

  ConfigIrrigacao? config;
  bool isLoading = false;
  bool isSaving = false;
  String? erro;

  Future<void> carregar() async {
    isLoading = true;
    erro = null;
    notifyListeners();
    try {
      config = await _service.buscarConfig();
    } catch (e) {
      erro = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> salvar(ConfigIrrigacao nova) async {
    isSaving = true;
    notifyListeners();
    try {
      await _service.atualizarConfig(nova);
      config = nova;
      return null;
    } catch (e) {
      return e.toString();
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }
}
