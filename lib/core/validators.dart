/// Funções de validação reutilizadas pelos formulários (TextFormField.validator).
class Validators {
  Validators._();

  static String? obrigatorio(String? value, [String campo = 'Campo']) {
    if (value == null || value.trim().isEmpty) return '$campo é obrigatório';
    return null;
  }

  static String? email(String? value) {
    final req = obrigatorio(value, 'E-mail');
    if (req != null) return req;
    final regex = RegExp(r'^[\w.\-+]+@[\w\-]+\.[\w.\-]+$');
    if (!regex.hasMatch(value!.trim())) return 'Informe um e-mail válido';
    return null;
  }

  static String? senha(String? value) {
    final req = obrigatorio(value, 'Senha');
    if (req != null) return req;
    if (value!.length < 6) return 'A senha deve ter ao menos 6 caracteres';
    return null;
  }

  /// Aceita vírgula ou ponto como separador decimal.
  static double? parseDouble(String? value) =>
      double.tryParse((value ?? '').trim().replaceAll(',', '.'));

  /// Número decimal dentro do intervalo (min, max]. Se [minInclusivo], [min, max].
  static String? decimal(String? value, {required double min, required double max, bool minInclusivo = false}) {
    final req = obrigatorio(value);
    if (req != null) return req;
    final n = parseDouble(value);
    if (n == null) return 'Informe um número válido';
    final abaixo = minInclusivo ? n < min : n <= min;
    if (abaixo || n > max) {
      return minInclusivo ? 'Valor deve estar entre $min e $max' : 'Valor deve ser maior que $min e até $max';
    }
    return null;
  }

  static String? inteiro(String? value, {int min = 1, int max = 1000000}) {
    final req = obrigatorio(value);
    if (req != null) return req;
    final n = int.tryParse(value!.trim());
    if (n == null) return 'Informe um número inteiro';
    if (n < min || n > max) return 'Valor deve estar entre $min e $max';
    return null;
  }

  /// Kc válido para a API: (0, 3.0].
  static String? kc(String? value) => decimal(value, min: 0, max: 3.0);
}
