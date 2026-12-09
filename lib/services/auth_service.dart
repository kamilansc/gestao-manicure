import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

enum TipoAutenticacao { login, cadastro }

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  // O GoogleSignIn só pode ser inicializado uma vez por execução do app.
  static Future<void>? _inicializacaoGoogle;

  /// Usuário logado no momento (ou null).
  User? get usuarioAtual => _auth.currentUser;

  /// Emite sempre que o usuário entra ou sai.
  Stream<User?> get usuarioMudou => _auth.authStateChanges();

  /// Emite também quando os dados do perfil mudam (ex.: nome salvo no cadastro).
  Stream<User?> get perfilMudou => _auth.userChanges();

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
      throw AuthException(_mensagemFirebase(e.code, TipoAutenticacao.cadastro));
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
      throw AuthException(_mensagemFirebase(e.code, TipoAutenticacao.cadastro));
    }
  }

  Future<void> entrarComEmail({
    required String email,
    required String senha,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: senha,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mensagemFirebase(e.code, TipoAutenticacao.login));
    }
  }

  Future<void> sair() async {
    await _auth.signOut();
    if (_inicializacaoGoogle != null) {
      await _googleSignIn.signOut();
    }
  }

  // o parametro tipoAutenticação recebe um enum (login, cadastro) para modificar
  // a mensagem genérica conforme o tipo de operação.
  String _mensagemFirebase(String codigo, TipoAutenticacao tipoAutenticacao) =>
      switch (codigo) {
        'email-already-in-use' => 'Este e-mail já está cadastrado.',
        'invalid-email' => 'E-mail inválido.',

        'invalid-credential' ||
        'user-not-found' ||
        'wrong-password' => 'E-mail ou senha incorretos.',

        'weak-password' => 'A senha deve ter pelo menos 6 caracteres.',
        'operation-not-allowed' => 'Este tipo de cadastro não está habilitado.',
        'account-exists-with-different-credential' =>
          'Já existe uma conta com este e-mail usando outro método de acesso.',
        'network-request-failed' => 'Sem conexão com a internet.',
        _ =>
          tipoAutenticacao == TipoAutenticacao.login
              ? 'Não foi possível fazer o login.'
              : 'Não foi possível concluir o cadastro. Tente novamente.',
      };
}

class AuthException implements Exception {
  final String mensagem;
  AuthException(this.mensagem);

  @override
  String toString() => mensagem;
}
