import 'package:flutter/material.dart';

String _doisDigitos(int n) => n.toString().padLeft(2, '0');

/// Ex.: 28/11 14:05
String formatarDataHora(DateTime d) =>
    '${_doisDigitos(d.day)}/${_doisDigitos(d.month)} ${_doisDigitos(d.hour)}:${_doisDigitos(d.minute)}';

/// Ex.: 25.3 °C ou "--" quando não há valor.
String formatarValor(double? valor, String unidade) =>
    valor == null ? '--' : '${valor.toStringAsFixed(1)} $unidade';

/// Card reutilizável que mostra o valor de um sensor.
class SensorCard extends StatelessWidget {
  final IconData icone;
  final Color cor;
  final String rotulo;
  final String valor;

  const SensorCard({
    super.key,
    required this.icone,
    required this.cor,
    required this.rotulo,
    required this.valor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Column(
            children: [
              Icon(icone, color: cor, size: 32),
              const SizedBox(height: 4),
              Text(valor, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text(rotulo, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
