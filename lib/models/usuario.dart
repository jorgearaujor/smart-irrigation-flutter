/// Model: usuário logado (retornado por GET /usuarios/me).
class Usuario {
  final String uid;
  final String nome;
  final String email;
  final String tipo; // 'Administrador' ou 'Visualizador'

  Usuario({required this.uid, required this.nome, required this.email, required this.tipo});

  bool get isAdmin => tipo == 'Administrador';

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      uid: json['uid'] ?? '',
      nome: json['nome'] ?? '',
      email: json['email'] ?? '',
      tipo: json['tipo'] ?? 'Visualizador',
    );
  }
}
