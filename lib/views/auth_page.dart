import '../utils/validadores.dart';

import 'package:flutter/material.dart';
import 'package:gestao_manicure/controllers/auth_controller.dart';
import 'package:gestao_manicure/widgets/campo_auth.dart';
import 'package:gestao_manicure/widgets/fundo_tela_principal.dart';
import 'package:gestao_manicure/widgets/indicador_carregando.dart';
import 'package:gestao_manicure/widgets/snackbar_mensagem.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final AuthController _controller = AuthController();
  final Color _corMelancia = const Color.fromARGB(255, 252, 108, 133);

  bool _googleEmAndamento = false;

  Future<void> _entrarComGoogle() async {
    FocusScope.of(context).unfocus();
    setState(() => _googleEmAndamento = true);

    try {
      await _controller.cadastrarComGoogle();
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(snackBarErro(e.mensagem));
    } finally {
      if (mounted) setState(() => _googleEmAndamento = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        extendBodyBehindAppBar: true,
        body: FundoTelaPrincipal(
          child: SafeArea(
            child: Column(
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: const BoxDecoration(
                    // color: Color.fromARGB(255, 252, 108, 133),
                    shape: BoxShape.circle,
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/logo_tela_principal.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                  // const Icon(Icons.auto_awesome, color: Colors.white, size: 38),
                ),
                const SizedBox(height: 4),
                const Text(
                  'BelaTHE',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Seu app de gestão de atendimentos e finanças',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 20),
                Container(
                  width: 300,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: TabBar(
                    overlayColor: WidgetStatePropertyAll(Colors.transparent),
                    dividerColor: Colors.transparent,
                    labelColor: _corMelancia,
                    unselectedLabelColor: Colors.grey.shade600,
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicatorPadding: const EdgeInsets.all(3),
                    indicator: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    tabs: [
                      Tab(icon: Icon(Icons.login), text: 'Login'),
                      Tab(icon: Icon(Icons.person_add), text: 'Cadastro'),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          height: 424,
                          child: const TabBarView(
                            children: [LoginPage(), CadastroPage()],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(32, 0, 32, 16),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Divider(color: Colors.grey.shade300),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Text(
                                      'ou',
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Divider(color: Colors.grey.shade300),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              OutlinedButton(
                                onPressed: _googleEmAndamento
                                    ? null
                                    : _entrarComGoogle,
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
                                child: _googleEmAndamento
                                    ? indicadorCarregando(_corMelancia)
                                    : Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Image.asset(
                                            'assets/images/icons8-google-logo-50.png',
                                            height: 22,
                                            width: 22,
                                            fit: BoxFit.contain,
                                          ),
                                          const SizedBox(width: 12),
                                          const Text('Continuar com o Google'),
                                        ],
                                      ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: keyboardHeight),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final Color corMelancia = const Color.fromARGB(255, 252, 108, 133);

  final AuthController _controller = AuthController();
  final _loginFormKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();

  bool _ocultarSenha = true;
  bool _loginEmAndamento = false;

  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  Future<void> _fazerLoginComEmail() async {
    if (!_loginFormKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _loginEmAndamento = true);

    try {
      await _controller.entrarComEmail(
        email: _emailController.text,
        senha: _senhaController.text,
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.mensagem)));
    } finally {
      if (mounted) setState(() => _loginEmAndamento = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
      child: Align(
        alignment: Alignment.topCenter,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.grey.shade200, width: 1),
          ),
          child: Form(
            key: _loginFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Entrar',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text(
                  'Bem-vindo de volta! \nAcesse sua agenda e suas finanças',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 24),
                CampoAuth(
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
                CampoAuth(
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
                    onPressed: () =>
                        setState(() => _ocultarSenha = !_ocultarSenha),
                  ),
                  validator: (valor) {
                    final senha = valor?.trim() ?? '';
                    if (senha.isEmpty) {
                      return 'Informe sua senha';
                    } else if (senha.length < 6) {
                      return 'Senha inválida.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _loginEmAndamento ? null : _fazerLoginComEmail,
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
                  child: _loginEmAndamento
                      ? indicadorCarregando(Colors.white)
                      : const Text('Entrar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CadastroPage extends StatefulWidget {
  const CadastroPage({super.key});

  @override
  State<CadastroPage> createState() => _CadastroPageState();
}

class _CadastroPageState extends State<CadastroPage> {
  final Color corMelancia = const Color.fromARGB(255, 252, 108, 133);

  final AuthController _controller = AuthController();
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();

  bool _cadastroEmAndamento = false;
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

    FocusScope.of(context).unfocus();
    setState(() => _cadastroEmAndamento = true);
    try {
      await _controller.cadastrarComEmail(
        nome: _nomeController.text,
        email: _emailController.text,
        senha: _senhaController.text,
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(snackBarErro(e.mensagem));
    } finally {
      if (mounted) setState(() => _cadastroEmAndamento = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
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
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Comece a organizar seus atendimentos',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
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

                        CampoAuth(
                          controller: _nomeController,
                          rotulo: 'Nome',
                          icone: Icons.person_outline,
                          textCapitalization: TextCapitalization.words,
                          enabled: !_carregando,
                          validator: (valor) =>
                              validarObrigatorio(valor, 'Informe seu nome.'),
                        ),
                        const SizedBox(height: 12),
                        CampoAuth(
                          controller: _emailController,
                          rotulo: 'E-mail',
                          icone: Icons.mail_outline,
                          keyboardType: TextInputType.emailAddress,
                          enabled: !_carregando,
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
                        CampoAuth(
                          controller: _senhaController,
                          rotulo: 'Senha',
                          icone: Icons.lock_outline,
                          obscureText: _ocultarSenha,
                          enabled: !_carregando,
                          sufixo: IconButton(
                            iconSize: 20,
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              _ocultarSenha
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: Colors.grey.shade600,
                            ),
                            onPressed: () =>
                                setState(() => _ocultarSenha = !_ocultarSenha),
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
                              ? indicadorCarregando(Colors.white)
                              : const Text('Cadastrar'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  CampoAuth(
                    controller: _emailController,
                    rotulo: 'E-mail',
                    icone: Icons.mail_outline,
                    keyboardType: TextInputType.emailAddress,
                    enabled: !_cadastroEmAndamento,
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
                  CampoAuth(
                    controller: _senhaController,
                    rotulo: 'Senha',
                    icone: Icons.lock_outline,
                    obscureText: _ocultarSenha,
                    enabled: !_cadastroEmAndamento,
                    sufixo: IconButton(
                      iconSize: 20,
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        _ocultarSenha
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: Colors.grey.shade600,
                      ),
                      onPressed: () =>
                          setState(() => _ocultarSenha = !_ocultarSenha),
                    ),
                    validator: (valor) => (valor == null || valor.length < 6)
                        ? 'A senha deve ter pelo menos 6 caracteres.'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  FilledButton(
                    onPressed: _cadastroEmAndamento ? null : _cadastrarComEmail,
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
                    child: _cadastroEmAndamento
                        ? indicadorCarregando(Colors.white)
                        : const Text('Cadastrar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
