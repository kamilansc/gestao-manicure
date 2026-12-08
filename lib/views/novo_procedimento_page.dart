import 'package:flutter/material.dart';
import 'package:currency_text_input_formatter/currency_text_input_formatter.dart';
import 'package:gestao_manicure/controllers/auth_controller.dart';
import 'package:gestao_manicure/controllers/procedimento_controller.dart';
import 'package:gestao_manicure/models/procedimento_model.dart';
import 'package:gestao_manicure/services/procedimento_service.dart';
import 'package:gestao_manicure/widgets/indicador_carregando.dart';

class NovoProcedimentoPage extends StatefulWidget {
  const NovoProcedimentoPage({super.key});

  @override
  State<NovoProcedimentoPage> createState() => _NovoProcedimentoPageState();
}

class _NovoProcedimentoPageState extends State<NovoProcedimentoPage> {
  final _corSucesso = Color(0xFF388E3C);
  final _fundoSucesso = Color(0xFFE8F5E9);
  final _corErro = Color(0xFFD83C58);
  final _fundoErro = Color(0xFFFFF5F7);

  final ProcedimentoController _controller = ProcedimentoController();
  late final String idUsuario;

  final _procedimentoFormKey = GlobalKey<FormState>();
  final _descricaoProcedimentoController = TextEditingController();
  final _precoProcedimentoController = TextEditingController();
  final _duracaoProcedimentoController = TextEditingController();

  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    idUsuario = AuthController().usuarioAtual!.uid;
  }

  @override
  void dispose() {
    _descricaoProcedimentoController.dispose();
    _precoProcedimentoController.dispose();
    _duracaoProcedimentoController.dispose();

    super.dispose();
  }

  Future<void> _adicionarProcedimento() async {
    final precoTexto = _precoProcedimentoController.text
        .replaceAll('R\$', '')
        .replaceAll(',', '.')
        .trim();
    final preco = double.tryParse(precoTexto);
    final duracaoEstimada = int.tryParse(
      _duracaoProcedimentoController.text.trim(),
    );

    if (preco == null ||
        preco <= 0 ||
        duracaoEstimada == null ||
        duracaoEstimada <= 0) {
      throw const FormatException();
    }

    final procedimento = ProcedimentoModel(
      idUsuario: idUsuario,
      descricao: _descricaoProcedimentoController.text,
      preco: preco,
      duracaoEstimada: duracaoEstimada,
    );
    await _controller.adicionarProcedimento(procedimento);
    return;
  }

  Future<void> _salvar() async {
    if (!_procedimentoFormKey.currentState!.validate()) {
      return;
    }

    setState(() => _salvando = true);

    try {
      await _adicionarProcedimento();

      if (!mounted) return;
      _mostrarMensagem('Procedimento salvo.', sucesso: true);
      Navigator.of(context).pop(true);
    } on FormatException {
      _mostrarMensagem('Informe valores válidos.');
    } on AppException catch (erro) {
      _mostrarMensagem(erro.mensagem);
    } catch (erro) {
      _mostrarMensagem('Não foi possível salvar.');
    } finally {
      if (mounted) {
        setState(() => _salvando = false);
      }
    }
  }

  void _mostrarMensagem(String mensagem, {bool sucesso = false}) {
    final overlay = Overlay.of(context);

    late OverlayEntry entrada;

    entrada = OverlayEntry(
      builder: (context) {
        return Positioned(
          top: MediaQuery.of(context).padding.top,
          left: 20,
          right: 20,
          child: IgnorePointer(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 280),
                child: Material(
                  color: (sucesso ? _fundoSucesso : _fundoErro).withValues(
                    alpha: 1,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  elevation: 0,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Text(
                      mensagem,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: (sucesso ? _corSucesso : _corErro),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    overlay.insert(entrada);

    Future.delayed(const Duration(seconds: 2), () {
      if (entrada.mounted) {
        entrada.remove();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsetsGeometry.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'NOVO PROCEDIMENTO',
                        style: TextStyle(
                          color: Color(0xFF9575CD),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const Text(
                        'Cadastrar Procedimento',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF392B36),
                        ),
                      ),
                    ],
                  ),

                  IconButton(
                    tooltip: 'Fechar',
                    icon: const Icon(Icons.close),
                    color: Color(0xFF8D7882),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Container(height: 0.5, color: Colors.grey.shade400),

              const SizedBox(height: 20),
              Form(
                key: _procedimentoFormKey,
                child: Column(
                  spacing: 15,
                  children: [
                    campo(
                      rotulo: 'Descrição do Procedimento*',
                      descricao: 'Ex.: Esmaltação Comum',
                      controller: _descricaoProcedimentoController,
                      validator: (valor) {
                        final descricao = valor?.trim() ?? '';
                        return descricao.isEmpty || valor == null
                            ? 'Preencha este campo.'
                            : null;
                      },
                    ),

                    Row(
                      spacing: 15,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Preço (R\$)*',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 8),

                              TextFormField(
                                controller: _precoProcedimentoController,
                                keyboardType: TextInputType.number,
                                validator: (valor) {
                                  final texto = (valor ?? '')
                                      .replaceAll(RegExp(r'[^0-9]'), '')
                                      .replaceAll(',', '.');

                                  final preco = double.tryParse(texto);

                                  if (preco == null) {
                                    return 'Preencha este campo.';
                                  }
                                  if (preco <= 0) {
                                    return 'Deve ser maior que zero.';
                                  }
                                  return null;
                                },
                                inputFormatters: [
                                  CurrencyTextInputFormatter.currency(
                                    locale: 'pt_BR',
                                    symbol: 'R\$ ',
                                    decimalDigits: 2,
                                  ),
                                ],
                                decoration: InputDecoration(
                                  errorStyle: TextStyle(fontSize: 10),
                                  hintText: 'R\$ 0,00',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: const BorderSide(
                                      color: Color.fromARGB(255, 252, 108, 133),
                                      width: 1.0,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: campo(
                            rotulo: 'Duração (min)*',
                            descricao: 'Ex.: 45',
                            controller: _duracaoProcedimentoController,
                            tipoTeclado: TextInputType.number,
                            validator: (valor) {
                              final duracao = int.tryParse(valor?.trim() ?? '');
                              if (duracao == null) {
                                return 'Preencha este campo.';
                              }
                              if (duracao <= 0) {
                                return 'Deve ser maior que zero.';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                            style: OutlinedButton.styleFrom(
                              backgroundColor: const Color(0xFFECEAEC),
                              foregroundColor: const Color(0xFF777177),
                              side: BorderSide.none,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Voltar'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: _salvando ? null : _salvar,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFDF6B8B),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _salvando
                                ? indicadorCarregando(Colors.white)
                                : const Text('Salvar'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget campo({
    required String rotulo,
    String? descricao,
    TextInputType? tipoTeclado,
    required TextEditingController controller,
    required String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          rotulo,
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: tipoTeclado ?? TextInputType.text,
          validator: validator,
          decoration: InputDecoration(
            errorStyle: const TextStyle(fontSize: 10),
            hintText: descricao ?? '',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color.fromARGB(255, 252, 108, 133),
                width: 1.0,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
