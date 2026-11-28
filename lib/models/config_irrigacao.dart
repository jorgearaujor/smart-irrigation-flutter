/// Model: configuração de irrigação do dispositivo.
class ConfigIrrigacao {
  double kc;
  String cultura;
  int faseCrescimento;
  double espacamentoPlantasM;
  double espacamentoLinhasM;
  double vazaoGotejadorLph;
  int numGotejadoresPlanta;
  int numeroTotalPlantas;
  double limiarUmidadeMinima;

  ConfigIrrigacao({
    required this.kc,
    required this.cultura,
    required this.faseCrescimento,
    required this.espacamentoPlantasM,
    required this.espacamentoLinhasM,
    required this.vazaoGotejadorLph,
    required this.numGotejadoresPlanta,
    required this.numeroTotalPlantas,
    required this.limiarUmidadeMinima,
  });

  factory ConfigIrrigacao.fromJson(Map<String, dynamic> json) {
    double d(String k) => (json[k] as num?)?.toDouble() ?? 0;
    int i(String k) => (json[k] as num?)?.toInt() ?? 0;
    return ConfigIrrigacao(
      kc: d('kc'),
      cultura: json['cultura'] ?? '',
      faseCrescimento: i('faseCrescimento') == 0 ? 1 : i('faseCrescimento'),
      espacamentoPlantasM: d('espacamento_plantas_m'),
      espacamentoLinhasM: d('espacamento_linhas_m'),
      vazaoGotejadorLph: d('vazao_gotejador_lph'),
      numGotejadoresPlanta: i('num_gotejadores_planta'),
      numeroTotalPlantas: i('numero_total_plantas'),
      limiarUmidadeMinima: d('limiar_umidade_minima'),
    );
  }

  Map<String, dynamic> toJson() => {
        'kc': kc,
        'cultura': cultura,
        'faseCrescimento': faseCrescimento,
        'espacamento_plantas_m': espacamentoPlantasM,
        'espacamento_linhas_m': espacamentoLinhasM,
        'vazao_gotejador_lph': vazaoGotejadorLph,
        'num_gotejadores_planta': numGotejadoresPlanta,
        'numero_total_plantas': numeroTotalPlantas,
        'limiar_umidade_minima': limiarUmidadeMinima,
      };
}
