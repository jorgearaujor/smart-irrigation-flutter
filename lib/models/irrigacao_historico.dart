/// Model: registro de uma irrigação realizada.
class IrrigacaoHistorico {
  final double? umidadeAtual; // umidade do solo no momento da irrigação (%)
  final String tempo; // duração informada pelo dispositivo
  final double? volumePorPlanta; // L
  final double? volumeTotal; // L
  final String data;
  final String hora;
  final String modo; // manual / automatico

  IrrigacaoHistorico({
    this.umidadeAtual,
    required this.tempo,
    this.volumePorPlanta,
    this.volumeTotal,
    required this.data,
    required this.hora,
    required this.modo,
  });

  bool get isManual => modo.toLowerCase().startsWith('manual');

  factory IrrigacaoHistorico.fromJson(Map<String, dynamic> json) {
    return IrrigacaoHistorico(
      umidadeAtual: (json['umidadeAtual'] as num?)?.toDouble(),
      tempo: json['tempo']?.toString() ?? '',
      volumePorPlanta: (json['volumePorPlanta'] as num?)?.toDouble(),
      volumeTotal: (json['volumeTotal'] as num?)?.toDouble(),
      data: json['data']?.toString() ?? '',
      hora: json['hora']?.toString() ?? '',
      modo: json['modo']?.toString() ?? '',
    );
  }
}
