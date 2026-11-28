import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:http/http.dart' as http;

import '../core/api_config.dart';

/// Erro amigável lançado quando a API responde com falha.
class ApiException implements Exception {
  final int? statusCode;
  final String message;
  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// Cliente HTTP base: monta a URL, envia o token (Bearer) e trata erros.
class ApiClient {
  String? token;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Uri _uri(String path) => Uri.parse('${ApiConfig.baseUrl}$path');

  Future<dynamic> get(String path) =>
      _enviar(() => http.get(_uri(path), headers: _headers));

  Future<dynamic> post(String path, Map<String, dynamic> body) =>
      _enviar(() => http.post(_uri(path), headers: _headers, body: jsonEncode(body)));

  Future<dynamic> put(String path, Map<String, dynamic> body) =>
      _enviar(() => http.put(_uri(path), headers: _headers, body: jsonEncode(body)));

  /// Executa a requisição e converte falhas de rede em mensagens claras.
  Future<dynamic> _enviar(Future<http.Response> Function() requisicao) async {
    final http.Response response;
    try {
      response = await requisicao().timeout(ApiConfig.timeout);
    } on TimeoutException {
      throw ApiException('A API demorou para responder. Tente novamente.');
    } on http.ClientException {
      // No navegador, "Failed to fetch" geralmente é CORS: a API só aceita a origem localhost:4200.
      final dica = kIsWeb && Uri.base.port != 4200
          ? ' Rode o app com: flutter run -d chrome --web-port 4200'
          : ' Verifique sua conexão e tente novamente.';
      throw ApiException('Não foi possível conectar à API.$dica');
    }
    return _handle(response);
  }

  dynamic _handle(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(utf8.decode(response.bodyBytes));
    }
    switch (response.statusCode) {
      case 401:
        throw ApiException('Sessão expirada. Faça login novamente.', statusCode: 401);
      case 403:
        throw ApiException('Apenas administradores podem realizar esta ação.', statusCode: 403);
      case 409:
        throw ApiException('Registro já existe.', statusCode: 409);
      default:
        String msg = 'Erro ${response.statusCode} ao acessar a API.';
        try {
          final body = jsonDecode(utf8.decode(response.bodyBytes));
          if (body is Map && body['message'] != null) msg = body['message'].toString();
        } catch (_) {}
        throw ApiException(msg, statusCode: response.statusCode);
    }
  }
}
