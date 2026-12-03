import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  // O GoogleSignIn só pode ser inicializado uma vez por execução do app.
  static Future<void>? _inicializacaoGoogle;

  /// Usuário logado no momento (ou null).
  User? get usuarioAtual => _auth.currentUser;

  /// Emite sempre que o usuário entra ou sai.
  Stream<User?> get usuarioMudou => _auth.authStateChanges();

  /// Cria a conta com e-mail e senha e salva o nome no perfil do usuário.
  Future<void> cadastrarComEmail({
    required String nome,
    required String email,
    required String senha,
  }) async {
    try {
      final credencial = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: senha,
      );
      await credencial.user?.updateDisplayName(nome.trim());
      await credencial.user?.reload();
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mensagemFirebase(e.code));
    }
  }

  /// Cadastra (ou entra, se a conta já existir) usando a conta Google.
  /// Retorna false se o usuário cancelar a escolha da conta.
  Future<bool> cadastrarComGoogle() async {
    try {
      _inicializacaoGoogle ??= _googleSignIn.initialize();
      await _inicializacaoGoogle;

      final conta = await _googleSignIn.authenticate();
      final idToken = conta.authentication.idToken;
      if (idToken == null) {
        throw AuthException('Não foi possível obter o token do Google.');
      }

      final credencial = GoogleAuthProvider.credential(idToken: idToken);
      await _auth.signInWithCredential(credencial);
      return true;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return false;
      throw AuthException('Erro ao entrar com o Google. Tente novamente.');
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mensagemFirebase(e.code));
    }
  }

  Future<void> sair() async {
    await _auth.signOut();
    if (_inicializacaoGoogle != null) {
      await _googleSignIn.signOut();
    }
  }

  String _mensagemFirebase(String codigo) => switch (codigo) {
    'email-already-in-use' => 'Este e-mail já está cadastrado.',
    'invalid-email' => 'E-mail inválido.',
    'weak-password' => 'A senha deve ter pelo menos 6 caracteres.',
    'operation-not-allowed' => 'Este tipo de cadastro não está habilitado.',
    'account-exists-with-different-credential' =>
      'Já existe uma conta com este e-mail usando outro método de acesso.',
    'network-request-failed' => 'Sem conexão com a internet.',
    _ => 'Não foi possível concluir o cadastro. Tente novamente.',
  };
}

class AuthException implements Exception {
  final String mensagem;
  AuthException(this.mensagem);

  @override
  String toString() => mensagem;
}
