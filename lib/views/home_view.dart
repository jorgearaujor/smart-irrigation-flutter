import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/auth_viewmodel.dart';
import 'login_view.dart';
import 'sobre_view.dart';
import 'tabs/config_tab.dart';
import 'tabs/culturas_tab.dart';
import 'tabs/historico_tab.dart';
import 'tabs/status_tab.dart';

/// Tela principal com navegação por abas (TabBar + TabBarView) e Drawer.
class HomeView extends StatelessWidget {
  static const routeName = '/home';
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Smart Irrigation'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.dashboard), text: 'Status'),
              Tab(icon: Icon(Icons.history), text: 'Histórico'),
              Tab(icon: Icon(Icons.eco), text: 'Culturas'),
              Tab(icon: Icon(Icons.settings), text: 'Config.'),
            ],
          ),
        ),
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              UserAccountsDrawerHeader(
                accountName: Text(auth.usuario?.nome ?? 'Usuário'),
                accountEmail: Text(
                    '${auth.usuario?.email ?? ''} • ${auth.usuario?.tipo ?? 'Visualizador'}'),
                currentAccountPicture: const CircleAvatar(child: Icon(Icons.person)),
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('Sobre o app'),
                onTap: () {
                  Navigator.pop(context); // fecha o drawer
                  Navigator.pushNamed(context, SobreView.routeName);
                },
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Sair'),
                onTap: () {
                  auth.logout();
                  Navigator.pushNamedAndRemoveUntil(context, LoginView.routeName, (_) => false);
                },
              ),
            ],
          ),
        ),
        body: const TabBarView(
          children: [StatusTab(), HistoricoTab(), CulturasTab(), ConfigTab()],
        ),
      ),
    );
  }
}
