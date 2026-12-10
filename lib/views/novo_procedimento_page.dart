import '../utils/validadores.dart';

import 'package:flutter/material.dart';
import 'package:currency_text_input_formatter/currency_text_input_formatter.dart';
import 'package:gestao_manicure/controllers/auth_controller.dart';
import 'package:gestao_manicure/controllers/procedimento_controller.dart';
import 'package:gestao_manicure/models/procedimento_model.dart';
import 'package:gestao_manicure/services/procedimento_service.dart';
import 'package:gestao_manicure/widgets/indicador_carregando.dart';
import 'package:gestao_manicure/widgets/snackbar_mensagem.dart';

class NovoProcedimentoPage extends StatefulWidget {
  const NovoProcedimentoPage({super.key, this.procedimento});

  // Se estiver editando, recebe procedimento passado pela função do botão
  // de edição do card.
  final ProcedimentoModel? procedimento;

  @override
  State<NovoProcedimentoPage> createState() => _NovoProcedimentoPageState();
}

class _NovoProcedimentoPageState extends State<NovoProcedimentoPage> {
  final ProcedimentoController _controller = ProcedimentoController();
  late final String idUsuario;

  final _procedimentoFormKey = GlobalKey<FormState>();
  final _descricaoProcedimentoController = TextEditingController();
  final _precoProcedimentoController = TextEditingController();
  final _duracaoProcedimentoController = TextEditingController();

  bool _salvando = false;
  late final bool _editando;
  String? _erroDescricaoDuplicada;

  @override
  void initState() {
    super.initState();
    idUsuario = AuthController().usuarioAtual!.uid;

    _editando = widget.procedimento != null;

    final procedimento = widget.procedimento;

    if (procedimento != null) {
      _descricaoProcedimentoController.text = procedimento.descricao;
      _precoProcedimentoController.text =
          'R\$ ${procedimento.preco.toStringAsFixed(2).replaceAll('.', ',')}';
      _duracaoProcedimentoController.text = procedimento.duracaoEstimada
          .toString();
    }
  }

  @override
  void dispose() {
    _descricaoProcedimentoController.dispose();
    _precoProcedimentoController.dispose();
    _duracaoProcedimentoController.dispose();

    super.dispose();
  }

  double? _converterPreco(String valor) {
    final texto = valor
        .replaceAll('R\$', '')
        .replaceAll('.', '')
        .replaceAll(',', '.')
        .trim();

    return double.tryParse(texto);
  }

  ProcedimentoModel _montarProcedimento() {
    final preco = _converterPreco(_precoProcedimentoController.text);
    final duracaoEstimada = int.tryParse(
      _duracaoProcedimentoController.text.trim(),
    );

    if (preco == null ||
        preco <= 0 ||
        duracaoEstimada == null ||
        duracaoEstimada <= 0) {
      throw const FormatException();
    }

    final procedimentoAtual = widget.procedimento;

    return ProcedimentoModel(
      id: procedimentoAtual?.id,
      idUsuario: procedimentoAtual?.idUsuario ?? idUsuario,
      descricao: _descricaoProcedimentoController.text.trim(),
      preco: preco,
      duracaoEstimada: duracaoEstimada,
      ativo: procedimentoAtual?.ativo ?? true,
      criadoEm: procedimentoAtual?.criadoEm,
    );
  }

  Future<void> _salvar() async {
    if (!_procedimentoFormKey.currentState!.validate()) {
      return;
    }

    setState(() => _salvando = true);

    try {
      final procedimento = _montarProcedimento();

      final descricaoExiste = await _controller.existeDescricaoAtiva(
        idUsuario: procedimento.idUsuario,
        descricao: procedimento.descricao,
        idProcedimentoAtual: procedimento.id,
      );

      if (descricaoExiste) {
        if (!mounted) return;

        setState(() {
          _erroDescricaoDuplicada =
              'Já existe um procedimento ativo com esta descrição.';
        });
        _procedimentoFormKey.currentState!.validate();
        return;
      }

      if (_editando) {
        await _controller.editarProcedimento(procedimento);
      } else {
        await _controller.adicionarProcedimento(procedimento);
      }

      if (!mounted) return;
      final mensagem = _editando
          ? 'Procedimento atualizado com sucesso!'
          : 'Procedimento salvo com sucesso!';

      ScaffoldMessenger.of(context).showSnackBar(snackBarSucesso(mensagem));
      Navigator.of(context).pop(true);
    } on FormatException {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(snackBarErro('Informe valores válidos.'));
    } on AppException catch (erro) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(snackBarErro(erro.mensagem));
    } catch (_) {
      if (!mounted) return;

      final mensagem = _editando
          ? 'Não foi possível editar o procedimento. Tente novamente.'
          : 'Não foi possível salvar o procedimento. Tente novamente.';

      ScaffoldMessenger.of(context).showSnackBar(snackBarErro(mensagem));
    } finally {
      if (mounted) {
        setState(() => _salvando = false);
      }
    }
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
                      Text(
                        _editando ? 'EDITAR PROCEDIMENTO' : 'NOVO PROCEDIMENTO',
                        style: TextStyle(
                          color: Color(0xFF9575CD),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                        ),
                      ),
                      Text(
                        _editando
                            ? 'Editar Procedimento'
                            : 'Cadastrar Procedimento',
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
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      onChanged: (_) {
                        if (_erroDescricaoDuplicada != null) {
                          setState(() => _erroDescricaoDuplicada = null);
                        }
                      },
                      validator: (valor) {
                        return validarObrigatorio(
                              valor,
                              'Informe a descrição.',
                            ) ??
                            _erroDescricaoDuplicada;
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
                                  final preco = _converterPreco(valor ?? '');

                                  if (preco == null) {
                                    return 'Informe o preço.';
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
                                  errorStyle: const TextStyle(
                                    color: Colors.red,
                                    fontSize: 10,
                                  ),
                                  hintText: 'R\$ 0,00',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: const BorderSide(
                                      color: Colors.red,
                                    ),
                                  ),
                                  focusedErrorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: const BorderSide(
                                      color: Colors.red,
                                      width: 2,
                                    ),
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
                                return 'Informe a duração.';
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
    AutovalidateMode? autovalidateMode,
    void Function(String)? onChanged,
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
          onChanged: onChanged,
          autovalidateMode: autovalidateMode,
          keyboardType: tipoTeclado ?? TextInputType.text,
          validator: validator,
          decoration: InputDecoration(
            errorStyle: const TextStyle(color: Colors.red, fontSize: 10),
            hintText: descricao ?? '',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color.fromARGB(255, 252, 108, 133),
                width: 1.0,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.red),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.red, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
