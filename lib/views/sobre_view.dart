import 'package:flutter/material.dart';

import '../core/api_config.dart';

/// Tela simples acessada pelo Drawer (exemplo de rota nomeada sem argumentos).
class SobreView extends StatelessWidget {
  static const routeName = '/sobre';
  const SobreView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sobre')),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Smart Irrigation - App Flutter', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 12),
            Text('Portabilidade do sistema de irrigação inteligente (ESP32 + API Spring) para Flutter.'),
            SizedBox(height: 12),
            Text('API: ${ApiConfig.baseUrl}'),
            Text('Dispositivo: ${ApiConfig.deviceId}'),
            SizedBox(height: 12),
            Text('Conceitos aplicados: abas, rotas nomeadas, ListView dinâmica, Provider, MVVM, '
                'consumo de API (http) e validação de formulários.'),
          ],
        ),
      ),
    );
  }
}
