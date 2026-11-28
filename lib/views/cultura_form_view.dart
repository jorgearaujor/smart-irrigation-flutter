import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/validators.dart';
import '../models/cultura.dart';
import '../viewmodels/cultura_viewmodel.dart';

/// Formulário de cadastro de cultura (POST /culturas) com validação.
class CulturaFormView extends StatefulWidget {
  static const routeName = '/cultura-form';
  const CulturaFormView({super.key});

  @override
  State<CulturaFormView> createState() => _CulturaFormViewState();
}

class _CulturaFormViewState extends State<CulturaFormView> {
  final _formKey = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _kcs = List.generate(4, (_) => TextEditingController());
  bool _salvando = false;

  @override
  void dispose() {
    _nome.dispose();
    for (final c in _kcs) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _salvando = true);
    final k = _kcs.map((c) => Validators.parseDouble(c.text)!).toList();
    final cultura = Cultura(nome: _nome.text.trim(), kc1: k[0], kc2: k[1], kc3: k[2], kc4: k[3]);
    final erro = await context.read<CulturaViewModel>().adicionar(cultura);
    if (!mounted) return;
    setState(() => _salvando = false);
    if (erro == null) {
      Navigator.pop(context, true); // volta para a lista informando sucesso
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<CulturaViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Nova cultura')),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nome,
              decoration: const InputDecoration(labelText: 'Nome da cultura', border: OutlineInputBorder()),
              validator: (v) {
                final req = Validators.obrigatorio(v, 'Nome');
                if (req != null) return req;
                if (v!.trim().length < 2) return 'Nome muito curto';
                if (vm.nomeJaExiste(v)) return 'Já existe uma cultura com esse nome';
                return null;
              },
            ),
            const SizedBox(height: 16),
            const Text('Coeficientes Kc por fase (0 < Kc ≤ 3,0)'),
            const SizedBox(height: 8),
            for (var i = 0; i < 4; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextFormField(
                  controller: _kcs[i],
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: 'Kc fase ${i + 1}', border: const OutlineInputBorder()),
                  validator: Validators.kc,
                ),
              ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _salvando ? null : _salvar,
              icon: _salvando
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.save),
              label: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}
