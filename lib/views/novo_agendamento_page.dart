import '../utils/formatadores.dart';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gestao_manicure/widgets/campo_endereco.dart';
import 'package:gestao_manicure/controllers/procedimento_controller.dart';
import 'package:gestao_manicure/models/procedimento_model.dart';
import 'package:gestao_manicure/controllers/atendimento_controller.dart';
import 'package:gestao_manicure/controllers/auth_controller.dart';
import 'package:gestao_manicure/models/atendimento_model.dart';
import 'package:gestao_manicure/widgets/snackbar_mensagem.dart';

class NovoAgendamentoPage extends StatefulWidget {
  /// Quando informado, o formulário abre preenchido para edição.
  final AtendimentoModel? atendimento;

  const NovoAgendamentoPage({super.key, this.atendimento});

  @override
  State<NovoAgendamentoPage> createState() => _NovoAgendamentoPageState();
}

class _NovoAgendamentoPageState extends State<NovoAgendamentoPage> {
  final TextEditingController _horarioController = TextEditingController();
  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _dataController = TextEditingController();
  final TextEditingController _enderecoController = TextEditingController();
  final AtendimentoController _atendimentoController = AtendimentoController();

  final ProcedimentoController _procedimentoController =
      ProcedimentoController();

  GeoPoint? _localizacaoSelecionada;

  final Map<String, ProcedimentoModel> procedimentosSelecionados = {};

  // Recebe o usuário para, posteriormente, na invocação da função,
  // passar o idUsuario logado
  late final String idUsuario;

  String? _erroNome;
  String? _erroData;
  String? _erroHorario;
  String? _erroEndereco;
  String? _erroProcedimentos;

  bool get _editando => widget.atendimento != null;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    idUsuario = AuthController().usuarioAtual!.uid;

    final atendimento = widget.atendimento;
    if (atendimento != null) {
      _preencherFormulario(atendimento);
    }
  }

  void _preencherFormulario(AtendimentoModel atendimento) {
    final data = atendimento.data;
    _nomeController.text = atendimento.nomeCliente;
    _enderecoController.text = atendimento.enderecoCliente;
    _localizacaoSelecionada = atendimento.localizacao;
    _dataController.text = formatarData(data);
    _horarioController.text = formatarHora(data);

    _atendimentoController
        .carregarProcedimentosParaEdicao(atendimento)
        .then((procedimentos) {
          if (!mounted) return;
          setState(() {
            for (final procedimento in procedimentos) {
              procedimentosSelecionados[procedimento.id!] = procedimento;
            }
          });
        })
        .catchError((_) {
          if (!mounted) return;
          setState(() {
            _erroProcedimentos =
                'Não foi possível carregar os procedimentos do atendimento.';
          });
        });
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _dataController.dispose();
    _enderecoController.dispose();
    _horarioController.dispose();
    super.dispose();
  }

  void abrirSeletorProcedimentos() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.55,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Escolha os procedimentos',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF392B36),
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                          color: const Color(0xFF8D7882),
                        ),
                      ],
                    ),
                  ),
                  const Divider(
                    color: Color(0xFFE9DDE1),
                    thickness: 0.8,
                    height: 1,
                  ),

                  Expanded(
                    child: StreamBuilder<List<ProcedimentoModel>>(
                      stream: _procedimentoController.carregarProcedimentos(
                        idUsuario,
                      ),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return const Center(
                            child: Text('Erro ao carregar procedimentos.'),
                          );
                        }

                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        final procedimentos = snapshot.data ?? [];

                        if (procedimentos.isEmpty) {
                          return const Center(
                            child: Text('Nenhum procedimento cadastrado.'),
                          );
                        }

                        return ListView.builder(
                          itemCount: procedimentos.length,
                          itemBuilder: (context, index) {
                            final procedimento = procedimentos[index];
                            final id = procedimento.id!;

                            final selecionado = procedimentosSelecionados
                                .containsKey(id);

                            return InkWell(
                              onTap: () {
                                setState(() {
                                  if (selecionado) {
                                    procedimentosSelecionados.remove(id);
                                  } else {
                                    procedimentosSelecionados[id] =
                                        procedimento;
                                  }
                                  _erroProcedimentos = null;
                                });

                                setModalState(() {});
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 13,
                                ),
                                decoration: const BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: Color(0xFFF0E5E8),
                                      width: 0.8,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            procedimento.descricao,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF392B36),
                                            ),
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            '${procedimento.duracaoEstimada} min',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF93858D),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      formatarMoeda(procedimento.preco),
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFFB94D68),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Icon(
                                      selecionado
                                          ? Icons.check_circle
                                          : Icons.add_circle_outline,
                                      color: const Color(0xFFFC6C85),
                                      size: 22,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  DateTime? obterDataHorario() {
    try {
      final partesData = _dataController.text.split('/');
      final partesHora = _horarioController.text.split(':');

      final dia = int.parse(partesData[0]);
      final mes = int.parse(partesData[1]);
      final ano = int.parse(partesData[2]);

      final hora = int.parse(partesHora[0]);
      final minuto = int.parse(partesHora[1]);

      return DateTime(ano, mes, dia, hora, minuto);
    } catch (e) {
      return null;
    }
  }

  Future<void> salvarAgendamento() async {
    if (_salvando) return;
    final dataHorario = obterDataHorario();

    setState(() {
      _erroNome = _nomeController.text.trim().isEmpty
          ? 'Informe o nome da cliente.'
          : null;

      _erroEndereco = _enderecoController.text.trim().isEmpty
          ? 'Informe o endereço do atendimento.'
          : null;

      _erroData = _dataController.text.isEmpty ? 'Selecione uma data.' : null;

      _erroHorario = _horarioController.text.isEmpty
          ? 'Selecione um horário.'
          : null;

      _erroProcedimentos = procedimentosSelecionados.isEmpty
          ? 'Selecione pelo menos um procedimento.'
          : null;

      if (dataHorario == null && _erroData == null && _erroHorario == null) {
        _erroData = 'Data ou horário inválido.';
      }
    });

    if (_erroNome != null ||
        _erroEndereco != null ||
        _erroData != null ||
        _erroHorario != null ||
        _erroProcedimentos != null) {
      return;
    }

    final dataHorarioValida = dataHorario!;

    setState(() => _salvando = true);

    try {
      final atendimento = widget.atendimento;
      if (atendimento != null) {
        await _atendimentoController.atualizarAgendamento(
          atendimentoOriginal: atendimento,
          nomeCliente: _nomeController.text.trim(),
          enderecoCliente: _enderecoController.text.trim(),
          localizacao: _localizacaoSelecionada,
          dataHorario: dataHorarioValida,
          procedimentos: procedimentosSelecionados.values.toList(),
        );
      } else {
        await _atendimentoController.criarAgendamento(
          idUsuario: idUsuario,
          nomeCliente: _nomeController.text.trim(),
          enderecoCliente: _enderecoController.text.trim(),
          localizacao: _localizacaoSelecionada,
          dataHorario: dataHorarioValida,
          procedimentos: procedimentosSelecionados.values.toList(),
        );
      }

      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        snackBarSucesso(
          _editando
              ? 'Agendamento atualizado com sucesso!'
              : 'Agendamento criado com sucesso!',
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _erroHorario = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _editando ? 'EDITAR AGENDAMENTO' : 'NOVO AGENDAMENTO',
                        style: TextStyle(
                          color: Color(0xFF9575CD),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                        ),
                      ),

                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: const Icon(
                          Icons.close,
                          color: Color(0xFF8D7882),
                          size: 21,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 2),

                  Text(
                    _editando ? 'Editar Atendimento' : 'Agendar Cliente',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF392B36),
                    ),
                  ),

                  const SizedBox(height: 10),

                  Container(height: 1, color: Colors.grey.shade400),
                ],
              ),

              const SizedBox(height: 25),

              const Text(
                'Nome da cliente',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              TextFormField(
                controller: _nomeController,
                decoration: InputDecoration(
                  hintText: 'Ex: Mariana Silva',
                  errorText: _erroNome,
                  errorStyle: const TextStyle(color: Colors.red, fontSize: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Color.fromARGB(255, 252, 108, 133),
                      width: 2.0,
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

              const SizedBox(height: 15),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Data',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        TextFormField(
                          controller: _dataController,
                          readOnly: true,
                          decoration: InputDecoration(
                            hintText: 'Ex: 01/01/2027',
                            errorText: _erroData,
                            errorStyle: const TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                            ),
                            suffixIcon: const Icon(
                              Icons.calendar_month,
                              size: 20,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Color.fromARGB(255, 252, 108, 133),
                                width: 2.0,
                              ),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(color: Colors.red),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Colors.red,
                                width: 2,
                              ),
                            ),
                          ),
                          onTap: () async {
                            final DateTime? dataEscolhida =
                                await showDatePicker(
                                  context: context,
                                  initialDate:
                                      obterDataHorario() ?? DateTime.now(),
                                  firstDate: DateTime(2000),
                                  lastDate: DateTime(2100),
                                );

                            if (dataEscolhida != null) {
                              setState(() {
                                _dataController.text = formatarData(
                                  dataEscolhida,
                                );
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 12),

                  SizedBox(
                    width: 135,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Horário',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),

                        TextFormField(
                          controller: _horarioController,
                          readOnly: true,
                          decoration: InputDecoration(
                            hintText: 'Ex:14:30',
                            errorText: _erroHorario,
                            errorStyle: const TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                            ),
                            suffixIcon: const Icon(Icons.access_time, size: 20),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Color.fromARGB(255, 252, 108, 133),
                                width: 2.0,
                              ),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(color: Colors.red),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Colors.red,
                                width: 2,
                              ),
                            ),
                          ),
                          onTap: () async {
                            final dataHorarioAtual = obterDataHorario();
                            TimeOfDay? horaEscolhida = await showTimePicker(
                              context: context,
                              initialTime: dataHorarioAtual != null
                                  ? TimeOfDay.fromDateTime(dataHorarioAtual)
                                  : const TimeOfDay(hour: 10, minute: 0),
                            );
                            if (horaEscolhida != null) {
                              final hora = horaEscolhida.hour
                                  .toString()
                                  .padLeft(2, '0');
                              final minuto = horaEscolhida.minute
                                  .toString()
                                  .padLeft(2, '0');
                              setState(() {
                                _horarioController.text = '$hora:$minuto';
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),
              const Text(
                'Endereço do atendimento',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              CampoEndereco(
                controller: _enderecoController,
                errorText: _erroEndereco,
                onLocalizacaoAlterada: (localizacao) {
                  _localizacaoSelecionada = localizacao;
                },
              ),

              const SizedBox(height: 20),

              const Text(
                'Selecione o procedimento',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              InkWell(
                onTap: abrirSeletorProcedimentos,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.add_circle_outline,
                        color: Color.fromARGB(255, 252, 108, 133),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(child: Text('Escolher procedimentos')),
                      const Icon(Icons.keyboard_arrow_down),
                    ],
                  ),
                ),
              ),

              if (_erroProcedimentos != null) ...[
                const SizedBox(height: 5),
                Text(
                  _erroProcedimentos!,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ],

              if (procedimentosSelecionados.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: procedimentosSelecionados.values.map((
                    procedimento,
                  ) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF5F7),
                        border: Border.all(
                          color: const Color(0xFFFC6C85),
                          width: 0.8,
                        ),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${procedimento.descricao} (${formatarMoeda(procedimento.preco)})',
                            style: const TextStyle(
                              color: Color(0xFFB94D68),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 5),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                procedimentosSelecionados.remove(
                                  procedimento.id,
                                );
                              });
                            },
                            child: const Icon(
                              Icons.close,
                              size: 14,
                              color: Color(0xFFB94D68),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],

              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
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
                      onPressed: _salvando ? null : salvarAgendamento,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFDF6B8B),
                        disabledBackgroundColor: const Color(0xFFDF6B8B)
                            .withValues(alpha: 0.6),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _salvando
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              _editando
                                  ? 'Salvar Alterações'
                                  : 'Criar Agendamento',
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
    );
  }
}
