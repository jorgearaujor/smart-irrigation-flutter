import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/api_config.dart';
import 'api_client.dart';

/// Faz login no Firebase Authentication (API REST) e devolve o ID token,
/// que é enviado à API Smart Irrigation no header Authorization.
class AuthService {
  Future<String> login(String email, String senha) async {
    final uri = Uri.parse(
      'https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=${ApiConfig.firebaseApiKey}',
    );
    final response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'email': email, 'password': senha, 'returnSecureToken': true}),
        )
        .timeout(ApiConfig.timeout);

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200) {
      final code = body['error']?['message']?.toString() ?? '';
      if (code.contains('INVALID') || code.contains('EMAIL_NOT_FOUND')) {
        throw ApiException('E-mail ou senha inválidos.');
      }
      throw ApiException('Falha no login: $code');
    }
    return body['idToken'] as String;
  }
}
