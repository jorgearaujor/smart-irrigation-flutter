/// Model: status atual do dispositivo de irrigação.
class DeviceStatus {
  final String modo; // 'manual' ou 'automatico'
  final bool autorizado;
  final double quantidadeAgua;
  final double? tempMin;
  final double? tempMax;
  final bool emExecucao;
  final double? latitude;

  DeviceStatus({
    required this.modo,
    required this.autorizado,
    required this.quantidadeAgua,
    required this.emExecucao,
    this.tempMin,
    this.tempMax,
    this.latitude,
  });

  bool get isManual => modo == 'manual';

  factory DeviceStatus.fromJson(Map<String, dynamic> json) {
    return DeviceStatus(
      modo: json['modo'] ?? 'automatico',
      autorizado: json['autorizado'] ?? false,
      quantidadeAgua: (json['quantidadeAgua'] as num?)?.toDouble() ?? 0,
      tempMin: (json['tempMin'] as num?)?.toDouble(),
      tempMax: (json['tempMax'] as num?)?.toDouble(),
      emExecucao: json['emExecucao'] ?? false,
      latitude: (json['latitude'] as num?)?.toDouble(),
    );
  }
}
