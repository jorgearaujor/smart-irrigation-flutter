import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/cultura_viewmodel.dart';
import '../cultura_detail_view.dart';
import '../cultura_form_view.dart';

/// Aba 2: lista dinâmica de culturas (ListView.builder) com busca e cadastro.
class CulturasTab extends StatefulWidget {
  const CulturasTab({super.key});

  @override
  State<CulturasTab> createState() => _CulturasTabState();
}

class _CulturasTabState extends State<CulturasTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<CulturaViewModel>().carregar());
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CulturaViewModel>();
    final isAdmin = context.watch<AuthViewModel>().isAdmin;
    final lista = vm.culturas;

    Widget corpo;
    if (vm.isLoading && vm.todas.isEmpty) {
      corpo = const Center(child: CircularProgressIndicator());
    } else if (vm.erro != null && vm.todas.isEmpty) {
      corpo = Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(vm.erro!, textAlign: TextAlign.center),
          TextButton(onPressed: vm.carregar, child: const Text('Tentar novamente')),
        ]),
      );
    } else if (lista.isEmpty) {
      corpo = const Center(child: Text('Nenhuma cultura encontrada'));
    } else {
      corpo = RefreshIndicator(
        onRefresh: vm.carregar,
        child: ListView.builder(
          itemCount: lista.length,
          itemBuilder: (context, index) {
            final c = lista[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: ListTile(
                leading: CircleAvatar(child: Text(c.nome.isNotEmpty ? c.nome[0].toUpperCase() : '?')),
                title: Text(c.nome),
                subtitle: Text('Kc: ${c.coeficientes.map((k) => k.toStringAsFixed(2)).join(' • ')}'),
                trailing: const Icon(Icons.chevron_right),
                // Navegação passando argumentos para a rota.
                onTap: () => Navigator.pushNamed(context, CulturaDetailView.routeName, arguments: c),
              ),
            );
          },
        ),
      );
    }

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Buscar cultura...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: vm.filtrar,
            ),
          ),
          Expanded(child: corpo),
        ],
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: () async {
                final criada = await Navigator.pushNamed(context, CulturaFormView.routeName);
                if (criada == true && context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(const SnackBar(content: Text('Cultura cadastrada com sucesso')));
                }
              },
              icon: const Icon(Icons.add),
              label: const Text('Nova cultura'),
            )
          : null,
    );
  }
}
