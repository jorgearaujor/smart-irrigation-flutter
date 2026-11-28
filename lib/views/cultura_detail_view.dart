import 'package:flutter/material.dart';

import '../models/cultura.dart';

/// Detalhe de uma cultura. Recebe a cultura via argumentos da rota.
class CulturaDetailView extends StatelessWidget {
  static const routeName = '/cultura-detalhe';
  const CulturaDetailView({super.key});

  static const _fases = ['Inicial', 'Desenvolvimento', 'Intermediária', 'Final'];

  @override
  Widget build(BuildContext context) {
    final cultura = ModalRoute.of(context)!.settings.arguments as Cultura;
    return Scaffold(
      appBar: AppBar(title: Text(cultura.nome)),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: cultura.coeficientes.length,
        separatorBuilder: (_, _) => const Divider(),
        itemBuilder: (_, i) => ListTile(
          leading: CircleAvatar(child: Text('${i + 1}')),
          title: Text('Fase ${i + 1} - ${_fases[i]}'),
          trailing: Text('Kc ${cultura.coeficientes[i].toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}
