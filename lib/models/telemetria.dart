/// Model: leitura dos sensores enviada pelo ESP32.
class Telemetria {
  final double? temperatura; // °C (DHT)
  final double? umidadeAr; // % (DHT)
  final double? umidadeSolo; // % (sensor de solo)
  final DateTime dataHora;

  Telemetria({this.temperatura, this.umidadeAr, this.umidadeSolo, required this.dataHora});

  factory Telemetria.fromJson(Map<String, dynamic> json) {
    return Telemetria(
      temperatura: (json['temperature'] as num?)?.toDouble(),
      umidadeAr: (json['humidity'] as num?)?.toDouble(),
      umidadeSolo: (json['soilPercent'] as num?)?.toDouble(),
      // A API envia o timestamp em milissegundos.
      dataHora: DateTime.fromMillisecondsSinceEpoch((json['timestamp'] as num?)?.toInt() ?? 0),
    );
  }
}
