import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/validators.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/status_viewmodel.dart';
import '../widgets/sensor_card.dart';

/// Aba 1: status do dispositivo e comandos de irrigação.
class StatusTab extends StatefulWidget {
  const StatusTab({super.key});

  @override
  State<StatusTab> createState() => _StatusTabState();
}

class _StatusTabState extends State<StatusTab> {
  @override
  void initState() {
    super.initState();
    // Busca os dados após o primeiro frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<StatusViewModel>().carregar());
  }

  void _mostrar(String? erro, String sucesso) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro ?? sucesso)));
  }

  Future<void> _dialogIrrigar() async {
    final formKey = GlobalKey<FormState>();
    final controller = TextEditingController();
    final litros = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Iniciar irrigação manual'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Quantidade de água (L)'),
            validator: (v) => Validators.decimal(v, min: 0, max: 10000),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(ctx, Validators.parseDouble(controller.text));
              }
            },
            child: const Text('Irrigar'),
          ),
        ],
      ),
    );
    if (litros == null || !mounted) return;
    final erro = await context.read<StatusViewModel>().iniciar(litros);
    _mostrar(erro, 'Comando de irrigação enviado');
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<StatusViewModel>();
    final isAdmin = context.watch<AuthViewModel>().isAdmin;
    final s = vm.status;

    if (vm.isLoading && s == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (vm.erro != null && s == null) {
      return _Erro(mensagem: vm.erro!, onRetry: vm.carregar);
    }
    if (s == null) return const SizedBox.shrink();

    return RefreshIndicator(
      onRefresh: vm.carregar,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: s.emExecucao ? Colors.blue.shade50 : null,
            child: ListTile(
              leading: Icon(s.emExecucao ? Icons.water : Icons.water_drop_outlined,
                  color: s.emExecucao ? Colors.blue : Colors.grey, size: 40),
              title: Text(s.emExecucao ? 'Irrigando agora' : 'Irrigação parada'),
              subtitle: Text('Quantidade de água: ${s.quantidadeAgua.toStringAsFixed(1)} L'),
            ),
          ),
          // Últimas leituras dos sensores.
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
            child: Text(
              vm.ultimaLeitura == null
                  ? 'Sensores (sem leituras nas últimas 24h)'
                  : 'Sensores • ${formatarDataHora(vm.ultimaLeitura!.dataHora)}',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          Row(
            children: [
              SensorCard(
                icone: Icons.thermostat,
                cor: Colors.orange,
                rotulo: 'Temperatura',
                valor: formatarValor(vm.ultimaLeitura?.temperatura, '°C'),
              ),
              SensorCard(
                icone: Icons.water_drop,
                cor: Colors.lightBlue,
                rotulo: 'Umidade do ar',
                valor: formatarValor(vm.ultimaLeitura?.umidadeAr, '%'),
              ),
              SensorCard(
                icone: Icons.grass,
                cor: Colors.brown,
                rotulo: 'Umidade do solo',
                valor: formatarValor(vm.ultimaLeitura?.umidadeSolo, '%'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.thermostat),
                  title: const Text('Temperatura (mín / máx)'),
                  trailing: Text('${s.tempMin?.toStringAsFixed(1) ?? '--'} / '
                      '${s.tempMax?.toStringAsFixed(1) ?? '--'} °C'),
                ),
                ListTile(
                  leading: const Icon(Icons.public),
                  title: const Text('Latitude'),
                  trailing: Text(s.latitude?.toStringAsFixed(4) ?? '--'),
                ),
              ],
            ),
          ),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.pan_tool),
                  title: const Text('Modo manual'),
                  subtitle: Text(s.isManual ? 'Manual' : 'Automático'),
                  value: s.isManual,
                  onChanged: isAdmin
                      ? (v) async => _mostrar(await vm.alternarModo(v), 'Modo alterado')
                      : null,
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.verified_user),
                  title: const Text('Irrigação automática autorizada'),
                  value: s.autorizado,
                  onChanged: isAdmin
                      ? (v) async => _mostrar(await vm.alternarAutorizacao(v), 'Autorização alterada')
                      : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (s.emExecucao)
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: isAdmin ? () async => _mostrar(await vm.parar(), 'Irrigação parada') : null,
              icon: const Icon(Icons.stop),
              label: const Text('Parar irrigação'),
            )
          else
            FilledButton.icon(
              onPressed: isAdmin && s.isManual ? _dialogIrrigar : null,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Iniciar irrigação manual'),
            ),
          if (!isAdmin)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('Somente administradores podem enviar comandos.',
                  textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
            ),
        ],
      ),
    );
  }
}

/// Widget reutilizável de erro com botão "tentar novamente".
class _Erro extends StatelessWidget {
  final String mensagem;
  final VoidCallback onRetry;
  const _Erro({required this.mensagem, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48, color: Colors.red),
            const SizedBox(height: 8),
            Text(mensagem, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: const Text('Tentar novamente')),
          ],
        ),
      ),
    );
  }
}
