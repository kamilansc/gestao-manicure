import 'package:flutter/material.dart';
import 'package:gestao_manicure/controllers/procedimento_controller.dart';
import 'package:gestao_manicure/models/procedimento_model.dart';
import 'package:gestao_manicure/controllers/atendimento_controller.dart';
import 'package:gestao_manicure/models/atendimento_model.dart';
import 'package:gestao_manicure/controllers/auth_controller.dart';


class NovoAgendamentoPage extends StatefulWidget {
  const NovoAgendamentoPage({super.key});

  @override
  State<NovoAgendamentoPage> createState() =>
      _NovoAgendamentoPageState();
}

class _NovoAgendamentoPageState extends State<NovoAgendamentoPage> {
  final TextEditingController _horarioController = TextEditingController();
  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _dataController = TextEditingController();
  final TextEditingController _enderecoController = TextEditingController();
  final AtendimentoController _atendimentoController = AtendimentoController();
  final AuthController _authController = AuthController();

  final ProcedimentoController _procedimentoController =
      ProcedimentoController();

  final Map<String, ProcedimentoModel> procedimentosSelecionados = {};

  // Recebe o usuário para, posteriormente, na invocação da função,
  // passar o idUsuario logado
  late final idUsuario;
  
  @override
  void initState() {
    super.initState();
    idUsuario = AuthController().usuarioAtual!.uid;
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
        return Container(
          height: MediaQuery.of(context).size.height * 0.55,
          decoration: const BoxDecoration(
            color: Color(0xFFFFFBEF),
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(25),
            ),
          ),
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Escolha os procedimentos',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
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

                        final selecionado =
                            procedimentosSelecionados.containsKey(id);

                        return ListTile(
                          title: Text(procedimento.descricao),
                          subtitle: Text(
                            'R\$ ${procedimento.preco.toStringAsFixed(2)}',
                          ),
                          trailing: Icon(
                            selecionado
                                ? Icons.check_circle
                                : Icons.add_circle_outline,
                            color: const Color.fromARGB(255, 252, 108, 133),
                          ),
                          onTap: () {
                            setState(() {
                              if (selecionado) {
                                procedimentosSelecionados.remove(id);
                              } else {
                                procedimentosSelecionados[id] = procedimento;
                              }
                            });
                          },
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

  Future<void> criarAgendamento() async {
    final dataHorario = obterDataHorario();

    if (_nomeController.text.trim().isEmpty ||
        _enderecoController.text.trim().isEmpty ||
        dataHorario == null ||
        procedimentosSelecionados.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Preencha todos os campos e selecione um procedimento.'),
        ),
      );
      return;
    }

    final itensProcedimentos = procedimentosSelecionados.values.map((p) {
      return ItemProcedimentoAtendimento(
        idProcedimento: p.id!,
        descricao: p.descricao,
        valorAplicado: p.preco,
      );
    }).toList();

    final usuario = _authController.usuarioAtual;
    if (usuario == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Você precisa estar logado para criar um agendamento.'),
        ),
      );
      return;
    }

    final atendimento = AtendimentoModel(
      idUsuario: usuario.uid,
      nomeCliente: _nomeController.text.trim(),
      enderecoCliente: _enderecoController.text.trim(),
      data: dataHorario,
      duracaoEstimada: 60,
      procedimentos: itensProcedimentos,
    );

    try {
      await _atendimentoController.adicionarAtendimento(atendimento);

      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Agendamento criado com sucesso!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao criar agendamento: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFFFFBEF),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
          ),
        ),
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20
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
                      const Text(
                        'NOVO AGENDAMENTO',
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

                  const Text(
                    'Agendar Cliente',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF392B36),
                    ),
                  ),

                  const SizedBox(height: 10),

                  Container(
                    height: 1,
                    color: Colors.grey.shade400,
                  ),
                ],
              ),

              const SizedBox(height: 25),

              const Text(
                'Nome da cliente',
                style: TextStyle(fontWeight: FontWeight.w600,fontSize: 14),
              ),
              TextFormField(
                controller: _nomeController,
                decoration: InputDecoration(
                  hintText: 'Ex: Mariana Silva',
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
                          style: TextStyle(fontWeight: FontWeight.w600,fontSize: 14),
                        ),
                        TextFormField(
                          controller: _dataController,
                          decoration: InputDecoration(
                            hintText: '30/11/2026',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 252, 108, 133), // Tom de rosa
                              width: 2.0, // Espessura da borda ao focar
                            ),
                          ),
                          ),
                        ),
                      ],
                    )
                  ),

                  const SizedBox(width: 12),

                  SizedBox(
                    width: 135,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Horário',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                        ),

                        TextFormField(
                          controller: _horarioController,
                          readOnly: true,
                          decoration: InputDecoration(
                            hintText: '14:30',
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
                          ),
                          onTap: () async {
                            TimeOfDay? horaEscolhida = await showTimePicker(
                              context: context,
                              initialTime: const TimeOfDay(hour: 10, minute: 0),
                            );
                            if (horaEscolhida != null) {
                              final hora = horaEscolhida.hour.toString().padLeft(2, '0');
                              final minuto = horaEscolhida.minute.toString().padLeft(2, '0');
                              setState(() {
                                _horarioController.text = '$hora:$minuto';
                              });
                            }
                          },
                              
                        )
                      ],
                    ),
                  )
                ],
              ),

              const SizedBox(height: 15),
              const Text(
                'Endereço do atendimento',
                style: TextStyle(fontWeight: FontWeight.w600,fontSize: 14),
              ),
              TextFormField(
                controller: _enderecoController,
                decoration: InputDecoration(
                  hintText: 'Rua, número, bairro(Teresina - PI)',
                  prefixIcon: const Icon(Icons.location_on_outlined,color:  Color.fromARGB(255, 252, 108, 133)),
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
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Selecione o procedimento',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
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
                      const Expanded(
                        child: Text('Escolher procedimentos'),
                      ),
                      const Icon(Icons.keyboard_arrow_down),
                    ],
                  ),
                ),
              ),

              if (procedimentosSelecionados.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: procedimentosSelecionados.values.map((procedimento) {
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
                            '${procedimento.descricao} (R\$ ${procedimento.preco.toStringAsFixed(0)})',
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
                                procedimentosSelecionados.remove(procedimento.id);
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
                      onPressed:criarAgendamento,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFDF6B8B),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Criar Agendamento',
                        style: TextStyle(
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