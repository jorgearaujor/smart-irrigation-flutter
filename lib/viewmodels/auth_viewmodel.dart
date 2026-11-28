import 'package:flutter/foundation.dart';

import '../models/usuario.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/irrigation_service.dart';

/// ViewModel de autenticação: guarda o usuário logado e o estado do login.
class AuthViewModel extends ChangeNotifier {
  final AuthService _authService;
  final ApiClient _api;
  final IrrigationService _service;

  AuthViewModel(this._authService, this._api, this._service);

  Usuario? usuario;
  bool isLoading = false;
  String? erro;

  bool get isLogado => _api.token != null;
  bool get isAdmin => usuario?.isAdmin ?? false;

  Future<bool> login(String email, String senha) async {
    isLoading = true;
    erro = null;
    notifyListeners();
    try {
      _api.token = await _authService.login(email.trim(), senha);
      try {
        usuario = await _service.getMe();
      } catch (_) {
        usuario = null; // perfil indisponível: app segue como visualizador
      }
      return true;
    } catch (e) {
      _api.token = null;
      erro = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void logout() {
    _api.token = null;
    usuario = null;
    notifyListeners();
  }
}
