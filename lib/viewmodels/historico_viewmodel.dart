import 'package:flutter/foundation.dart';

import '../models/irrigacao_historico.dart';
import '../models/telemetria.dart';
import '../services/irrigation_service.dart';

/// Períodos disponíveis para consulta do histórico.
enum Periodo {
  dia('24h', Duration(days: 1)),
  semana('7 dias', Duration(days: 7)),
  mes('30 dias', Duration(days: 30));

  final String rotulo;
  final Duration duracao;
  const Periodo(this.rotulo, this.duracao);
}

/// ViewModel do histórico: irrigações realizadas e leituras dos sensores.
class HistoricoViewModel extends ChangeNotifier {
  final IrrigationService _service;
  HistoricoViewModel(this._service);

  Periodo periodo = Periodo.semana;
  List<IrrigacaoHistorico> irrigacoes = [];
  List<Telemetria> leituras = [];
  bool isLoading = false;
  String? erro;

  /// Soma dos volumes irrigados no período.
  double get volumeTotalPeriodo => irrigacoes.fold(0, (soma, i) => soma + (i.volumeTotal ?? 0));

  double? _media(Iterable<double?> valores) {
    final v = valores.whereType<double>().toList();
    if (v.isEmpty) return null;
    return v.reduce((a, b) => a + b) / v.length;
  }

  double? get mediaTemperatura => _media(leituras.map((l) => l.temperatura));
  double? get mediaUmidadeAr => _media(leituras.map((l) => l.umidadeAr));
  double? get mediaUmidadeSolo => _media(leituras.map((l) => l.umidadeSolo));

  void alterarPeriodo(Periodo novo) {
    if (novo == periodo) return;
    periodo = novo;
    carregar();
  }

  Future<void> carregar() async {
    isLoading = true;
    erro = null;
    notifyListeners();
    try {
      final ate = DateTime.now();
      final de = ate.subtract(periodo.duracao);
      final resultados = await Future.wait([
        _service.buscarHistoricoIrrigacao(de, ate),
        _service.buscarTelemetria(de, ate),
      ]);
      irrigacoes = resultados[0] as List<IrrigacaoHistorico>;
      leituras = resultados[1] as List<Telemetria>;
    } catch (e) {
      erro = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
