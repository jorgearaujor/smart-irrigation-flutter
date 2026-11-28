import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/historico_viewmodel.dart';
import '../widgets/sensor_card.dart';

/// Aba 4: histórico de irrigações e de leituras dos sensores.
/// Usa abas internas (TabBar aninhada) para separar os dois históricos.
class HistoricoTab extends StatefulWidget {
  const HistoricoTab({super.key});

  @override
  State<HistoricoTab> createState() => _HistoricoTabState();
}

class _HistoricoTabState extends State<HistoricoTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<HistoricoViewModel>().carregar());
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HistoricoViewModel>();

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: SegmentedButton<Periodo>(
              segments: Periodo.values
                  .map((p) => ButtonSegment(value: p, label: Text(p.rotulo)))
                  .toList(),
              selected: {vm.periodo},
              onSelectionChanged: (s) => vm.alterarPeriodo(s.first),
            ),
          ),
          const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.history), text: 'Irrigações'),
              Tab(icon: Icon(Icons.sensors), text: 'Sensores'),
            ],
          ),
          Expanded(
            child: vm.isLoading
                ? const Center(child: CircularProgressIndicator())
                : vm.erro != null
                    ? Center(
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          Text(vm.erro!, textAlign: TextAlign.center),
                          TextButton(onPressed: vm.carregar, child: const Text('Tentar novamente')),
                        ]),
                      )
                    : const TabBarView(children: [_ListaIrrigacoes(), _ListaLeituras()]),
          ),
        ],
      ),
    );
  }
}

class _ListaIrrigacoes extends StatelessWidget {
  const _ListaIrrigacoes();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HistoricoViewModel>();
    final lista = vm.irrigacoes;

    return RefreshIndicator(
      onRefresh: vm.carregar,
      child: ListView.builder(
        // +1 para o card de resumo no topo.
        itemCount: lista.isEmpty ? 2 : lista.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Card(
              margin: const EdgeInsets.all(12),
              color: Colors.blue.shade50,
              child: ListTile(
                leading: const Icon(Icons.water, color: Colors.blue),
                title: Text('${lista.length} irrigação(ões) em ${vm.periodo.rotulo}'),
                subtitle: Text('Volume total: ${vm.volumeTotalPeriodo.toStringAsFixed(1)} L'),
              ),
            );
          }
          if (lista.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(32),
              child: Text('Nenhuma irrigação no período', textAlign: TextAlign.center),
            );
          }
          final i = lista[index - 1];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: i.isManual ? Colors.orange.shade100 : Colors.green.shade100,
                child: Icon(i.isManual ? Icons.pan_tool : Icons.autorenew,
                    color: i.isManual ? Colors.orange : Colors.green),
              ),
              title: Text('${i.data} às ${i.hora}'),
              subtitle: Text(
                'Modo: ${i.modo}  •  Duração: ${i.tempo}\n'
                'Umidade do solo: ${formatarValor(i.umidadeAtual, '%')}',
              ),
              isThreeLine: true,
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(formatarValor(i.volumeTotal, 'L'), style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('${formatarValor(i.volumePorPlanta, 'L')}/planta', style: const TextStyle(fontSize: 11)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ListaLeituras extends StatelessWidget {
  const _ListaLeituras();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HistoricoViewModel>();
    final lista = vm.leituras;

    return RefreshIndicator(
      onRefresh: vm.carregar,
      child: ListView.separated(
        itemCount: lista.isEmpty ? 2 : lista.length + 1,
        separatorBuilder: (_, index) => index == 0 ? const SizedBox.shrink() : const Divider(height: 1),
        itemBuilder: (context, index) {
          if (index == 0) {
            // Médias do período.
            return Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  SensorCard(
                    icone: Icons.thermostat,
                    cor: Colors.orange,
                    rotulo: 'Temp. média',
                    valor: formatarValor(vm.mediaTemperatura, '°C'),
                  ),
                  SensorCard(
                    icone: Icons.water_drop,
                    cor: Colors.lightBlue,
                    rotulo: 'Umid. ar média',
                    valor: formatarValor(vm.mediaUmidadeAr, '%'),
                  ),
                  SensorCard(
                    icone: Icons.grass,
                    cor: Colors.brown,
                    rotulo: 'Umid. solo média',
                    valor: formatarValor(vm.mediaUmidadeSolo, '%'),
                  ),
                ],
              ),
            );
          }
          if (lista.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(32),
              child: Text('Nenhuma leitura no período', textAlign: TextAlign.center),
            );
          }
          final l = lista[index - 1];
          return ListTile(
            dense: true,
            leading: const Icon(Icons.schedule),
            title: Text(formatarDataHora(l.dataHora)),
            trailing: Wrap(
              spacing: 12,
              children: [
                _Valor(Icons.thermostat, Colors.orange, formatarValor(l.temperatura, '°C')),
                _Valor(Icons.water_drop, Colors.lightBlue, formatarValor(l.umidadeAr, '%')),
                _Valor(Icons.grass, Colors.brown, formatarValor(l.umidadeSolo, '%')),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Valor extends StatelessWidget {
  final IconData icone;
  final Color cor;
  final String texto;
  const _Valor(this.icone, this.cor, this.texto);

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icone, size: 16, color: cor),
      const SizedBox(width: 2),
      Text(texto),
    ]);
  }
}
