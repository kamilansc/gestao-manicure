import 'package:flutter/material.dart';
import 'package:gestao_manicure/controllers/auth_controller.dart';
import 'package:gestao_manicure/widgets/snackbar_mensagem.dart';

enum _TipoCadastro { email, google }

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final Color corMelancia = const Color.fromARGB(255, 252, 108, 133);
  final Color corRoxo = const Color.fromARGB(255, 155, 123, 234);

  final AuthController _controller = AuthController();
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();

  // Qual cadastro está em andamento (null = nenhum), para mostrar o
  // carregamento só no botão que foi clicado.
  _TipoCadastro? _cadastroEmAndamento;
  bool get _carregando => _cadastroEmAndamento != null;
  bool _ocultarSenha = true;

  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  Future<void> _cadastrarComEmail() async {
    if (!_formKey.currentState!.validate()) return;

    await _executar(
      _TipoCadastro.email,
      () => _controller.cadastrarComEmail(
        nome: _nomeController.text,
        email: _emailController.text,
        senha: _senhaController.text,
      ),
    );
  }

  Future<void> _cadastrarComGoogle() async {
    await _executar(
      _TipoCadastro.google,
      () => _controller.cadastrarComGoogle(),
    );
  }

  /// Executa a ação mostrando o carregamento no botão do [tipo] informado
  /// e exibindo erros em um SnackBar.
  Future<void> _executar(
    _TipoCadastro tipo,
    Future<void> Function() acao,
  ) async {
    FocusScope.of(context).unfocus();
    setState(() => _cadastroEmAndamento = tipo);
    try {
      await acao();
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(snackBarErro(e.mensagem));
    } finally {
      if (mounted) setState(() => _cadastroEmAndamento = null);
    }
  }

  Widget _indicadorCarregando(Color cor) => SizedBox(
    width: 20,
    height: 20,
    child: CircularProgressIndicator(color: cor, strokeWidth: 2.5),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        // Center + SingleChildScrollView: centraliza verticalmente quando
        // cabe na tela e permite rolar quando não cabe (ex.: teclado aberto).
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 20,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.grey.shade200, width: 1),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Criar conta',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 24),

                          _campo(
                            controller: _nomeController,
                            rotulo: 'Nome',
                            icone: Icons.person_outline,
                            textCapitalization: TextCapitalization.words,
                            validator: (valor) =>
                                (valor == null || valor.trim().isEmpty)
                                ? 'Informe seu nome.'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          _campo(
                            controller: _emailController,
                            rotulo: 'E-mail',
                            icone: Icons.mail_outline,
                            keyboardType: TextInputType.emailAddress,
                            validator: (valor) {
                              final email = valor?.trim() ?? '';
                              if (email.isEmpty) return 'Informe seu e-mail.';
                              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                  .hasMatch(email)) {
                                return 'E-mail inválido.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          _campo(
                            controller: _senhaController,
                            rotulo: 'Senha',
                            icone: Icons.lock_outline,
                            obscureText: _ocultarSenha,
                            sufixo: IconButton(
                              iconSize: 20,
                              visualDensity: VisualDensity.compact,
                              icon: Icon(
                                _ocultarSenha
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: Colors.grey.shade600,
                              ),
                              onPressed: () => setState(
                                () => _ocultarSenha = !_ocultarSenha,
                              ),
                            ),
                            validator: (valor) =>
                                (valor == null || valor.length < 6)
                                ? 'A senha deve ter pelo menos 6 caracteres.'
                                : null,
                          ),
                          const SizedBox(height: 20),
                          FilledButton(
                            onPressed: _carregando ? null : _cadastrarComEmail,
                            style: FilledButton.styleFrom(
                              backgroundColor: corMelancia,
                              foregroundColor: Colors.white,
                              minimumSize: const Size.fromHeight(44),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              textStyle: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                            child: _cadastroEmAndamento == _TipoCadastro.email
                                ? _indicadorCarregando(Colors.white)
                                : const Text('Cadastrar'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(child: Divider(color: Colors.grey.shade300)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'ou',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ),
                      Expanded(child: Divider(color: Colors.grey.shade300)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton(
                    onPressed: _carregando ? null : _cadastrarComGoogle,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.black87,
                      backgroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(44),
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    child: _cadastroEmAndamento == _TipoCadastro.google
                        ? _indicadorCarregando(corMelancia)
                        : const Text('Entrar com o Google'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _campo({
    required TextEditingController controller,
    required String rotulo,
    required IconData icone,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.none,
    bool obscureText = false,
    Widget? sufixo,
  }) {
    OutlineInputBorder borda(Color cor) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: cor),
    );

    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      obscureText: obscureText,
      enabled: !_carregando,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        labelText: rotulo,
        labelStyle: TextStyle(fontSize: 14, color: Colors.grey.shade600),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        prefixIcon: Icon(icone, color: corMelancia, size: 20),
        prefixIconConstraints: const BoxConstraints(minWidth: 40),
        suffixIcon: sufixo,
        filled: true,
        fillColor: Colors.grey.shade50,
        floatingLabelStyle: TextStyle(color: corMelancia),
        border: borda(Colors.grey.shade200),
        enabledBorder: borda(Colors.grey.shade200),
        focusedBorder: borda(corMelancia),
      ),
    );
  }
}
