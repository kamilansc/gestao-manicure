import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';

export '../services/auth_service.dart' show AuthException;

class AuthController {
  final AuthService _service = AuthService();

  User? get usuarioAtual => _service.usuarioAtual;

  Stream<User?> get usuarioMudou => _service.usuarioMudou;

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
