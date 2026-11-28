import 'package:flutter/foundation.dart';

import '../models/device_status.dart';
import '../models/telemetria.dart';
import '../services/irrigation_service.dart';

/// ViewModel do status do dispositivo e dos comandos (modo, autorização, irrigar).
class StatusViewModel extends ChangeNotifier {
  final IrrigationService _service;
  StatusViewModel(this._service);

  DeviceStatus? status;
  Telemetria? ultimaLeitura; // temperatura, umidade do ar e do solo mais recentes
  bool isLoading = false;
  String? erro;

  Future<void> carregar() async {
    isLoading = true;
    erro = null;
    notifyListeners();
    try {
      // Status e última leitura dos sensores em paralelo.
      final agora = DateTime.now();
      final leiturasFuture = _service
          .buscarTelemetria(agora.subtract(const Duration(days: 1)), agora, limite: 1)
          .then<List<Telemetria>?>((l) => l)
          .catchError((_) => null); // sensores indisponíveis não impedem mostrar o status
      status = await _service.buscarStatus();
      final leituras = await leiturasFuture;
      if (leituras != null) {
        ultimaLeitura = leituras.isEmpty ? null : leituras.first;
      }
    } catch (e) {
      erro = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> _executar(Future<void> Function() acao) async {
    try {
      await acao();
      await carregar();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> alternarModo(bool manual) =>
      _executar(() => _service.alterarModo(manual ? 'manual' : 'automatico'));

  Future<String?> alternarAutorizacao(bool valor) => _executar(() => _service.alterarAutorizacao(valor));

  Future<String?> iniciar(double litros) => _executar(() => _service.iniciarIrrigacao(litros));

  Future<String?> parar() => _executar(_service.pararIrrigacao);
}
