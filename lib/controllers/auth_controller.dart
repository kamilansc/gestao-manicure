import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';

export '../services/auth_service.dart' show AuthException;

class AuthController {
  final AuthService _service = AuthService();

  User? get usuarioAtual => _service.usuarioAtual;

  Stream<User?> get usuarioMudou => _service.usuarioMudou;

  Stream<User?> get perfilMudou => _service.perfilMudou;

  /// Nome para exibir no perfil: o nome cadastrado ou, se não houver,
  /// a parte do e-mail antes do "@".
  String nomeDoUsuario(User? usuario) {
    final nome = usuario?.displayName?.trim() ?? '';
    if (nome.isNotEmpty) return nome;

    final email = usuario?.email ?? '';
    if (email.contains('@')) return email.split('@').first;

    return 'Usuário';
  }

  /// Inicial maiúscula do nome, usada na foto de perfil padrão.
  String inicialDoNome(String nome) =>
      nome.isEmpty ? '?' : String.fromCharCode(nome.runes.first).toUpperCase();

  Future<void> cadastrarComEmail({
    required String nome,
    required String email,
    required String senha,
  }) async {
    await _service.cadastrarComEmail(nome: nome, email: email, senha: senha);
  }

  Future<bool> cadastrarComGoogle() async {
    return await _service.cadastrarComGoogle();
  }

  Future<void> entrarComEmail({
    required String email,
    required String senha,
  }) async {
    await _service.entrarComEmail(email: email, senha: senha);
  }

  Future<void> sair() async {
    await _service.sair();
  }
}
