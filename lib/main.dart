import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/irrigation_service.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/config_viewmodel.dart';
import 'viewmodels/cultura_viewmodel.dart';
import 'viewmodels/historico_viewmodel.dart';
import 'viewmodels/status_viewmodel.dart';
import 'views/cultura_detail_view.dart';
import 'views/cultura_form_view.dart';
import 'views/home_view.dart';
import 'views/login_view.dart';
import 'views/sobre_view.dart';

void main() {
  // Instâncias compartilhadas (camada Model/serviços).
  final api = ApiClient();
  final service = IrrigationService(api);

  runApp(
    // Provider: disponibiliza os ViewModels para toda a árvore de widgets.
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel(AuthService(), api, service)),
        ChangeNotifierProvider(create: (_) => StatusViewModel(service)),
        ChangeNotifierProvider(create: (_) => CulturaViewModel(service)),
        ChangeNotifierProvider(create: (_) => ConfigViewModel(service)),
        ChangeNotifierProvider(create: (_) => HistoricoViewModel(service)),
      ],
      child: const SmartIrrigationApp(),
    ),
  );
}

class SmartIrrigationApp extends StatelessWidget {
  const SmartIrrigationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Irrigation',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.green, useMaterial3: true),
      // Navegação por rotas nomeadas.
      initialRoute: LoginView.routeName,
      routes: {
        LoginView.routeName: (_) => const LoginView(),
        HomeView.routeName: (_) => const HomeView(),
        CulturaFormView.routeName: (_) => const CulturaFormView(),
        CulturaDetailView.routeName: (_) => const CulturaDetailView(),
        SobreView.routeName: (_) => const SobreView(),
      },
    );
  }
}
