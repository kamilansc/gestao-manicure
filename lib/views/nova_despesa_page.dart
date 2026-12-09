import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';
import '../controllers/despesa_controller.dart';
import '../widgets/snackbar_mensagem.dart';
import '../models/despesa_model.dart';

class NovaDespesaPage extends StatefulWidget {
  final DespesaModel? despesa;

  const NovaDespesaPage({super.key, this.despesa});

  @override
  State<NovaDespesaPage> createState() => _NovaDespesaPageState();
}

class _NovaDespesaPageState extends State<NovaDespesaPage> {
  final Color corRoxo = const Color(0xFF9575CD);
  final Color corTexto = const Color(0xFF392B36);
  final Color corRosa = const Color(0xFFDF6B8B);
  final Color corBordaFoco = const Color.fromARGB(255, 252, 108, 133);

  final _formKey = GlobalKey<FormState>();

  final TextEditingController _descricaoController = TextEditingController();
  final TextEditingController _categoriaController = TextEditingController();
  final TextEditingController _valorController = TextEditingController();
  final TextEditingController _dataController = TextEditingController();
  final DespesaController _despesaController = DespesaController();
  final AuthController _authController = AuthController();

  bool _salvando = false;
  DateTime? _dataSelecionada;

  @override
  void initState() {
    super.initState();
    final despesa = widget.despesa;
    if (despesa == null) return;
    _descricaoController.text = despesa.descricao;
    _categoriaController.text = despesa.categoria;
    _valorController.text = despesa.valor
        .toStringAsFixed(2)
        .replaceAll('.', ',');
    _dataSelecionada = despesa.data;
    final dia = despesa.data.day.toString().padLeft(2, '0');
    final mes = despesa.data.month.toString().padLeft(2, '0');
    _dataController.text = '$dia/$mes/${despesa.data.year}';
  }

  Future<void> _salvarDespesa() async {
    if (_salvando) return;

    final formularioValido = _formKey.currentState!.validate();
    if (!formularioValido) return;

    final usuario = _authController.usuarioAtual!;

    final valor = double.parse(
      _valorController.text.trim().replaceAll(',', '.'),
    );

    setState(() {
      _salvando = true;
    });

    try {
      await _despesaController.salvarDespesa(
        id: widget.despesa?.id,
        idUsuario: usuario.uid,
        descricao: _descricaoController.text,
        categoria: _categoriaController.text,
        valor: valor,
        data: _dataSelecionada!,
      );
    } catch (erro) {
      if (!mounted) return;

      setState(() {
        _salvando = false;
      });

      final mensagem = erro is ArgumentError
          ? erro.message.toString()
          : 'Não foi possível salvar a despesa. Tente novamente.';

      ScaffoldMessenger.of(context).showSnackBar(snackBarErro(mensagem));
      return;
    }

    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);

    Navigator.pop(context);

    messenger.showSnackBar(snackBarSucesso('Despesa salva com sucesso!'));
  }

  @override
  void dispose() {
    _descricaoController.dispose();
    _categoriaController.dispose();
    _valorController.dispose();
    _dataController.dispose();
    super.dispose();
  }

  Future<void> _selecionarData() async {
    final hoje = DateTime.now();

    final data = await showDatePicker(
      context: context,
      initialDate:
          (_dataSelecionada ?? hoje).isBefore(DateTime(hoje.year, hoje.month))
          ? hoje
          : _dataSelecionada ?? hoje,
      firstDate: DateTime(hoje.year, hoje.month, 1),
      lastDate: DateTime(hoje.year, hoje.month, hoje.day),
    );

    if (data == null || !mounted) return;

    setState(() {
      _dataSelecionada = data;

      final dia = data.day.toString().padLeft(2, '0');
      final mes = data.month.toString().padLeft(2, '0');

      _dataController.text = '$dia/$mes/${data.year}';
    });
  }

  Widget _tituloCampo(String texto) {
    return Text(
      texto,
      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
    );
  }

  InputDecoration _decoracaoCampo({
    required String dica,
    String? prefixo,
    Widget? iconeFinal,
  }) {
    return InputDecoration(
      hintText: dica,
      prefixIcon: prefixo == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(left: 12, right: 4),
              child: Text(prefixo),
            ),
      prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      suffixIcon: iconeFinal,
      errorMaxLines: 2,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: corBordaFoco, width: 2),
      ),
    );
  }

  String? _validarObrigatorio(String? valor, String mensagem) {
    if (valor == null || valor.trim().isEmpty) {
      return mensagem;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.despesa == null
                          ? 'NOVA DESPESA'
                          : 'EDITAR DESPESA',
                      style: TextStyle(
                        color: corRoxo,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      tooltip: 'Fechar',
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                Text(
                  widget.despesa == null
                      ? 'Adicionar despesa'
                      : 'Editar despesa',
                  style: TextStyle(
                    color: corTexto,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Divider(color: Colors.grey.shade400),
                const SizedBox(height: 20),

                _tituloCampo('Descrição'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _descricaoController,
                  decoration: _decoracaoCampo(dica: 'Ex: Caixa de luvas'),
                  validator: (valor) =>
                      _validarObrigatorio(valor, 'Informe a descrição.'),
                ),
                const SizedBox(height: 16),
                _tituloCampo('Categoria'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _categoriaController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: _decoracaoCampo(dica: 'Ex: Descartáveis'),
                  validator: (valor) =>
                      _validarObrigatorio(valor, 'Informe a categoria.'),
                ),
                const SizedBox(height: 16),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _tituloCampo('Valor'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _valorController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: _decoracaoCampo(
                              dica: '0,00',
                              prefixo: 'R\$ ',
                            ),
                            validator: (texto) {
                              final valor = double.tryParse(
                                (texto ?? '').trim().replaceAll(',', '.'),
                              );

                              if (valor == null ||
                                  !valor.isFinite ||
                                  valor <= 0) {
                                return 'Informe um valor maior que zero.';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _tituloCampo('Data'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _dataController,
                            readOnly: true,
                            onTap: _selecionarData,
                            decoration: _decoracaoCampo(
                              dica: 'dd/mm/aaaa',
                              iconeFinal: const Icon(
                                Icons.calendar_month,
                                size: 20,
                              ),
                            ),
                            validator: (valor) {
                              if (_dataSelecionada == null) {
                                return 'Selecione a data.';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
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
                        onPressed: _salvando ? null : _salvarDespesa,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: corRosa,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _salvando
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                widget.despesa == null
                                    ? 'Salvar despesa'
                                    : 'Salvar alterações',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
