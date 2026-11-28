import '../core/api_config.dart';
import '../models/config_irrigacao.dart';
import '../models/cultura.dart';
import '../models/device_status.dart';
import '../models/irrigacao_historico.dart';
import '../models/telemetria.dart';
import '../models/usuario.dart';
import 'api_client.dart';

/// Camada de acesso aos endpoints da API Smart Irrigation.
class IrrigationService {
  final ApiClient api;
  IrrigationService(this.api);

  String get _device => '/devices/${ApiConfig.deviceId}';

  // ---------- Usuário ----------
  Future<Usuario> getMe() async => Usuario.fromJson(await api.get('/usuarios/me'));

  // ---------- Culturas (Create / Read) ----------
  Future<List<Cultura>> listarCulturas() async {
    final List<dynamic> data = await api.get('/culturas');
    return data.map((e) => Cultura.fromJson(e)).toList();
  }

  Future<Cultura> criarCultura(Cultura cultura) async {
    return Cultura.fromJson(await api.post('/culturas', cultura.toJson()));
  }

  // ---------- Configuração (Read / Update) ----------
  Future<ConfigIrrigacao> buscarConfig() async =>
      ConfigIrrigacao.fromJson(await api.get('$_device/config-irrigacao'));

  Future<void> atualizarConfig(ConfigIrrigacao config) async {
    await api.put('$_device/config-irrigacao', config.toJson());
  }

  // ---------- Histórico ----------
  String _periodo(DateTime de, DateTime ate) =>
      'from=${Uri.encodeQueryComponent(de.toUtc().toIso8601String())}'
      '&to=${Uri.encodeQueryComponent(ate.toUtc().toIso8601String())}';

  /// Leituras dos sensores (mais recentes primeiro).
  Future<List<Telemetria>> buscarTelemetria(DateTime de, DateTime ate, {int limite = 500}) async {
    final List<dynamic> data = await api.get('$_device/telemetry?${_periodo(de, ate)}&limit=$limite');
    return data.map((e) => Telemetria.fromJson(e)).toList();
  }

  /// Irrigações realizadas (mais recentes primeiro).
  Future<List<IrrigacaoHistorico>> buscarHistoricoIrrigacao(DateTime de, DateTime ate) async {
    final List<dynamic> data = await api.get('$_device/irrigation-history?${_periodo(de, ate)}');
    return data.map((e) => IrrigacaoHistorico.fromJson(e)).toList();
  }

  // ---------- Status e comandos ----------
  Future<DeviceStatus> buscarStatus() async => DeviceStatus.fromJson(await api.get('$_device/status'));

  Future<void> iniciarIrrigacao(double litros) async {
    await api.post('$_device/irrigation/start', {'quantidadeAgua': litros});
  }

  Future<void> pararIrrigacao() async {
    await api.post('$_device/irrigation/stop', {});
  }

  Future<void> alterarModo(String modo) async {
    await api.put('$_device/mode', {'modo': modo});
  }

  Future<void> alterarAutorizacao(bool autorizado) async {
    await api.put('$_device/authorization', {'autorizado': autorizado});
  }
}
