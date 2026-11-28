import 'package:flutter_test/flutter_test.dart';
import 'package:smart_irrigation_app/core/validators.dart';
import 'package:smart_irrigation_app/models/cultura.dart';
import 'package:smart_irrigation_app/models/irrigacao_historico.dart';
import 'package:smart_irrigation_app/models/telemetria.dart';

void main() {
  test('validação de Kc', () {
    expect(Validators.kc(''), isNotNull);
    expect(Validators.kc('0'), isNotNull);
    expect(Validators.kc('3,5'), isNotNull);
    expect(Validators.kc('1,15'), isNull);
  });

  test('validação de e-mail', () {
    expect(Validators.email('abc'), isNotNull);
    expect(Validators.email('a@b.com'), isNull);
  });

  test('Cultura fromJson/toJson', () {
    final c = Cultura.fromJson({'nome': 'Milho', 'kc1': 0.3, 'kc2': 0.7, 'kc3': 1.2, 'kc4': 0.6});
    expect(c.nome, 'Milho');
    expect(c.toJson()['kc3'], 1.2);
  });

  test('Telemetria fromJson (timestamp em ms)', () {
    final t = Telemetria.fromJson(
        {'temperature': 25.5, 'humidity': 60, 'soilPercent': 42.0, 'timestamp': 1764300000000});
    expect(t.temperatura, 25.5);
    expect(t.umidadeAr, 60.0);
    expect(t.umidadeSolo, 42.0);
    expect(t.dataHora.toUtc().year, 2025);
  });

  test('IrrigacaoHistorico fromJson', () {
    final h = IrrigacaoHistorico.fromJson({
      'umidadeAtual': 30.0, 'tempo': '00:05:00', 'volumePorPlanta': 1.5,
      'volumeTotal': 15.0, 'data': '28/11/2026', 'hora': '08:00', 'modo': 'manual',
    });
    expect(h.isManual, isTrue);
    expect(h.volumeTotal, 15.0);
  });
}
