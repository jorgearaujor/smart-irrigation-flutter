/// Model: cultura agrícola com os coeficientes Kc de cada fase de crescimento.
class Cultura {
  final String nome;
  final double kc1;
  final double kc2;
  final double kc3;
  final double kc4;

  Cultura({
    required this.nome,
    required this.kc1,
    required this.kc2,
    required this.kc3,
    required this.kc4,
  });

  List<double> get coeficientes => [kc1, kc2, kc3, kc4];

  /// Converte o JSON recebido da API em objeto Dart.
  factory Cultura.fromJson(Map<String, dynamic> json) {
    return Cultura(
      nome: json['nome'] ?? '',
      kc1: (json['kc1'] as num?)?.toDouble() ?? 0,
      kc2: (json['kc2'] as num?)?.toDouble() ?? 0,
      kc3: (json['kc3'] as num?)?.toDouble() ?? 0,
      kc4: (json['kc4'] as num?)?.toDouble() ?? 0,
    );
  }

  /// Converte o objeto em JSON para enviar à API.
  Map<String, dynamic> toJson() => {
        'nome': nome,
        'kc1': kc1,
        'kc2': kc2,
        'kc3': kc3,
        'kc4': kc4,
      };
}
