/// Configurações de acesso à API Smart Irrigation.
class ApiConfig {
  ApiConfig._();

  /// URL base da API publicada no Render.
  static const String baseUrl = 'https://smart-irrigation-api-bhii.onrender.com/api';

  /// Dispositivo (ESP32) que o app controla.
  static const String deviceId = 'esp32-01';

  /// Chave pública (web) do projeto Firebase usada no login por e-mail/senha.
  static const String firebaseApiKey = 'AIzaSyCwbDbnzVwO9WuwJKsFTsMJ5RD_nvcQd-4';

  /// O Render "dorme" quando fica ocioso; a primeira requisição pode demorar.
  static const Duration timeout = Duration(seconds: 60);
}
