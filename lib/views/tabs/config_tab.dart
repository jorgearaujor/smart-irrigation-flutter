import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/validators.dart';
import '../../models/config_irrigacao.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/config_viewmodel.dart';
import '../../viewmodels/cultura_viewmodel.dart';

/// Aba 3: edição da configuração de irrigação (GET + PUT) com validação.
class ConfigTab extends StatefulWidget {
  const ConfigTab({super.key});

  @override
  State<ConfigTab> createState() => _ConfigTabState();
}

class _ConfigTabState extends State<ConfigTab> {
  final _formKey = GlobalKey<FormState>();
  final _espPlantas = TextEditingController();
  final _espLinhas = TextEditingController();
  final _vazao = TextEditingController();
  final _gotejadores = TextEditingController();
  final _plantas = TextEditingController();
  final _limiar = TextEditingController();
  String? _cultura;
  int _fase = 1;
  ConfigIrrigacao? _preenchidoCom;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ConfigViewModel>().carregar();
      final culturas = context.read<CulturaViewModel>();
      if (culturas.todas.isEmpty) culturas.carregar();
    });
  }

  @override
  void dispose() {
    for (final c in [_espPlantas, _espLinhas, _vazao, _gotejadores, _plantas, _limiar]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Copia os valores vindos da API para os campos (uma vez por config carregada).
  void _preencher(ConfigIrrigacao c) {
    if (identical(_preenchidoCom, c)) return;
    _preenchidoCom = c;
    _espPlantas.text = c.espacamentoPlantasM.toString();
    _espLinhas.text = c.espacamentoLinhasM.toString();
    _vazao.text = c.vazaoGotejadorLph.toString();
    _gotejadores.text = c.numGotejadoresPlanta.toString();
    _plantas.text = c.numeroTotalPlantas.toString();
    _limiar.text = c.limiarUmidadeMinima.toString();
    _cultura = c.cultura.isEmpty ? null : c.cultura;
    _fase = c.faseCrescimento.clamp(1, 4);
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    final culturas = context.read<CulturaViewModel>().todas;
    final selecionada = culturas.where((c) => c.nome == _cultura).firstOrNull;
    final atual = context.read<ConfigViewModel>().config!;

    final nova = ConfigIrrigacao(
      // O Kc acompanha a cultura e a fase escolhidas.
      kc: selecionada?.coeficientes[_fase - 1] ?? atual.kc,
      cultura: _cultura!,
      faseCrescimento: _fase,
      espacamentoPlantasM: Validators.parseDouble(_espPlantas.text)!,
      espacamentoLinhasM: Validators.parseDouble(_espLinhas.text)!,
      vazaoGotejadorLph: Validators.parseDouble(_vazao.text)!,
      numGotejadoresPlanta: int.parse(_gotejadores.text.trim()),
      numeroTotalPlantas: int.parse(_plantas.text.trim()),
      limiarUmidadeMinima: Validators.parseDouble(_limiar.text)!,
    );
    final erro = await context.read<ConfigViewModel>().salvar(nova);
    _preenchidoCom = nova;
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(erro ?? 'Configuração salva com sucesso')));
  }

  Widget _campo(TextEditingController c, String label, String? Function(String?) validator,
      {bool decimal = true, required bool enabled}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        enabled: enabled,
        keyboardType: TextInputType.numberWithOptions(decimal: decimal),
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ConfigViewModel>();
    final culturas = context.watch<CulturaViewModel>().todas;
    final isAdmin = context.watch<AuthViewModel>().isAdmin;

    if (vm.isLoading && vm.config == null) return const Center(child: CircularProgressIndicator());
    if (vm.config == null) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(vm.erro ?? 'Configuração não encontrada', textAlign: TextAlign.center),
          TextButton(onPressed: vm.carregar, child: const Text('Tentar novamente')),
        ]),
      );
    }
    _preencher(vm.config!);

    // Garante que a cultura atual apareça no dropdown mesmo que não esteja no catálogo.
    final nomes = {...culturas.map((c) => c.nome), ?_cultura}.toList()..sort();

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            initialValue: _cultura,
            decoration: const InputDecoration(labelText: 'Cultura', border: OutlineInputBorder()),
            items: nomes.map((n) => DropdownMenuItem(value: n, child: Text(n))).toList(),
            onChanged: isAdmin ? (v) => setState(() => _cultura = v) : null,
            validator: (v) => v == null ? 'Selecione uma cultura' : null,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _fase,
            decoration: const InputDecoration(labelText: 'Fase de crescimento', border: OutlineInputBorder()),
            items: const [
              DropdownMenuItem(value: 1, child: Text('1 - Inicial')),
              DropdownMenuItem(value: 2, child: Text('2 - Desenvolvimento')),
              DropdownMenuItem(value: 3, child: Text('3 - Intermediária')),
              DropdownMenuItem(value: 4, child: Text('4 - Final')),
            ],
            onChanged: isAdmin ? (v) => setState(() => _fase = v ?? 1) : null,
          ),
          const SizedBox(height: 12),
          _campo(_espPlantas, 'Espaçamento entre plantas (m)', (v) => Validators.decimal(v, min: 0, max: 100),
              enabled: isAdmin),
          _campo(_espLinhas, 'Espaçamento entre linhas (m)', (v) => Validators.decimal(v, min: 0, max: 100),
              enabled: isAdmin),
          _campo(_vazao, 'Vazão do gotejador (L/h)', (v) => Validators.decimal(v, min: 0, max: 1000),
              enabled: isAdmin),
          _campo(_gotejadores, 'Gotejadores por planta', (v) => Validators.inteiro(v, max: 100),
              decimal: false, enabled: isAdmin),
          _campo(_plantas, 'Número total de plantas', (v) => Validators.inteiro(v),
              decimal: false, enabled: isAdmin),
          _campo(_limiar, 'Limiar de umidade mínima (%)',
              (v) => Validators.decimal(v, min: 0, max: 100, minInclusivo: true),
              enabled: isAdmin),
          Text('Kc atual: ${vm.config!.kc.toStringAsFixed(2)}', style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 12),
          if (isAdmin)
            FilledButton.icon(
              onPressed: vm.isSaving ? null : _salvar,
              icon: const Icon(Icons.save),
              label: Text(vm.isSaving ? 'Salvando...' : 'Salvar configuração'),
            )
          else
            const Text('Somente administradores podem alterar a configuração.',
                textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
