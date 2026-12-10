import 'package:flutter/material.dart';
import 'package:gestao_manicure/controllers/atendimento_controller.dart';
import 'package:gestao_manicure/controllers/auth_controller.dart';
import 'package:gestao_manicure/widgets/divisor_pontilhado.dart';
import 'package:gestao_manicure/widgets/endereco_atendimento.dart';
import 'package:gestao_manicure/models/atendimento_model.dart';
import 'package:gestao_manicure/views/confirmacao_atendimento_page.dart';
import 'package:gestao_manicure/views/novo_agendamento_page.dart';
import 'package:gestao_manicure/widgets/botao_acao.dart';
import 'package:gestao_manicure/widgets/cabecalho.dart';
import 'package:gestao_manicure/widgets/mensagem_estado_tela.dart';
import 'package:gestao_manicure/widgets/snackbar_mensagem.dart';
import 'package:gestao_manicure/widgets/calendario_agenda.dart';

class AtendimentosPage extends StatefulWidget {
  const AtendimentosPage({super.key});

  @override
  State<AtendimentosPage> createState() => _AtendimentosPageState();
}

class _AtendimentosPageState extends State<AtendimentosPage> {
  String get _data => _formatarData(_dataSelecionada);
  final Color corMelancia = Color.fromARGB(255, 252, 108, 133);
  final Color corRoxo = Color.fromARGB(255, 155, 123, 234);
  final Color corRosaClaro = const Color.fromARGB(255, 240, 227, 233);
  final Color corRosaGoiaba = Color.fromARGB(255, 220, 105, 137);


  final AtendimentoController _controller = AtendimentoController();

  late final String _idUsuario;
  DateTime _dataSelecionada = DateTime.now();

  bool get _estaEmHoje {
    final hoje = DateTime.now();

    return _dataSelecionada.year == hoje.year &&
        _dataSelecionada.month == hoje.month &&
        _dataSelecionada.day == hoje.day;
  }

  late Stream<List<AtendimentoModel>> _atendimentosStream;
  late Stream<List<AtendimentoModel>> _atendimentosMesStream;

  @override
  void initState() {
    super.initState();

    _idUsuario = AuthController().usuarioAtual!.uid;

    _atualizarAtendimentos();
  }

  void _atualizarAtendimentos() {
    _atendimentosStream = _controller.carregarAtendimentos(
      idUsuario: _idUsuario,
      dia: _dataSelecionada,
    );

    _atendimentosMesStream = _controller.carregarAtendimentosDoMes(
      idUsuario: _idUsuario,
      mes: _dataSelecionada,
    );
  }

  void _selecionarData(DateTime data) {
    setState(() {
      _dataSelecionada = DateTime(data.year, data.month, data.day);
      _atualizarAtendimentos();
    });
  }

  void _voltarParaHoje() {
    _selecionarData(DateTime.now());
  }

  String _formatarData(DateTime data) {
    const meses = [
      'JAN', 'FEV', 'MAR', 'ABR',
      'MAI', 'JUN', 'JUL', 'AGO',
      'SET', 'OUT', 'NOV', 'DEZ',
    ];

    const diasDaSemana = [
      'SEG', 'TER', 'QUA', 'QUI', 'SEX', 'SÁB', 'DOM',
    ];

    return '${diasDaSemana[data.weekday - 1]}, '
        '${data.day} ${meses[data.month - 1]}';
  }

  String _formatarHora(DateTime data) {
    final hora = data.hour.toString();
    final minuto = data.minute.toString().padLeft(2, '0');
    return '$hora:$minuto';
  }

  String _formatarDuracaoEstimada(int duracaoEstimada) {
    final horas = duracaoEstimada ~/ 60;
    final min = duracaoEstimada - horas * 60;
    return horas > 0 && min > 0
        ? '${horas}h $min min'
        : horas <= 0
        ? '$min min'
        : '${horas}h';
  }

  String _formatarValor(double valor) =>
      'R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')}';

  void _editarAtendimento(AtendimentoModel atendimento) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => NovoAgendamentoPage(atendimento: atendimento),
    );
  }

  Future<void> _confirmarExclusao(AtendimentoModel atendimento) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Excluir atendimento'),
        content: Text(
          'Deseja excluir o atendimento de ${atendimento.nomeCliente} '
          'às ${_formatarHora(atendimento.data)}? '
          'Esta ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            style: TextButton.styleFrom(foregroundColor: Colors.grey.shade700),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmado != true || !mounted) return;

    try {
      await _controller.excluirAtendimento(atendimento.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(snackBarSucesso('Atendimento excluído com sucesso!'));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(snackBarErro('Não foi possível excluir o atendimento.'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: CabecalhoPagina(
                    rotulo: _data,
                    titulo: 'Atendimentos do dia',
                    dicaBotao: 'Novo agendamento',
                    onAdicionar: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) => const NovoAgendamentoPage(),
                      );
                    },
                    dicaBotaoSecundario: 'Abrir calendário',
                    onBotaoSecundario: () {
                      showDialog(
                        context: context,
                        builder: (context) {
                          return Dialog(
                            backgroundColor: Colors.white,
                            insetPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 24,
                            ),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxHeight: MediaQuery.of(context).size.height * 0.9,
                              ),
                              child:StreamBuilder<List<AtendimentoModel>>(
                                stream: _atendimentosMesStream,
                                builder: (context, snapshot) {
                                  final diasComAtendimento =  _controller.extrairDiasComAtendimento(snapshot.data ?? []);

                                  return CalendarioAgenda(
                                    dataSelecionada: _dataSelecionada,
                                    diasComAtendimento: diasComAtendimento,
                                    onDataSelecionada: (data) {
                                      _selecionarData(data);
                                      Navigator.of(context).pop();
                                    },
                                    onVoltarParaHoje: () {
                                      _voltarParaHoje();
                                      Navigator.of(context).pop();
                                    },
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: StreamBuilder<List<AtendimentoModel>>(
                      stream: _atendimentosStream,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return MensagemEstadoTela(
                            mensagem:
                                'Erro ao carregar atendimentos:\n${snapshot.error}',
                            tipo: TipoMensagemEstadoTela.erro,
                          );
                        }

                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return Center(
                            child: CircularProgressIndicator(color: corMelancia),
                          );
                        }

                        // Agendados primeiro, concluídos por último; dentro de
                        // cada grupo, por horário.
                        final atendimentos = [...?snapshot.data]
                          ..sort((a, b) {
                            final porStatus = (a.status == 'concluido' ? 1 : 0)
                                .compareTo(b.status == 'concluido' ? 1 : 0);
                            return porStatus != 0
                                ? porStatus
                                : a.data.compareTo(b.data);
                          });
                        final qtdAgendados = atendimentos
                            .where((a) => a.status == 'agendado')
                            .length;
                        final qtdConcluidos = atendimentos
                            .where((a) => a.status == 'concluido')
                            .length;

                        return Column(
                          children: [
                            _resumoDoDia(
                              total: atendimentos.length,
                              agendados: qtdAgendados,
                              concluidos: qtdConcluidos,
                            ),
                            const SizedBox(height: 16),
                            Expanded(
                              child: atendimentos.isEmpty
                                  ? const MensagemEstadoTela(
                                      mensagem: 'Nenhum atendimento para esta data.',
                                    )
                                  : ListView.separated(
                                      padding: const EdgeInsets.only(bottom: 90),
                                      itemCount: atendimentos.length,
                                      separatorBuilder: (_, _) =>
                                          const SizedBox(height: 12),
                                      itemBuilder: (context, index) =>
                                          _cardAtendimento(atendimentos[index]),
                                    ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
                ],
            ), 
            if (!_estaEmHoje)
              Positioned(
                bottom: 20,
                left: 0,
                right: 0,
                child: Center(
                  child: ElevatedButton.icon(
                    onPressed: _voltarParaHoje,
                    label: const Text(
                      'Voltar para hoje',
                      style: TextStyle(fontSize: 13)
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: corMelancia,
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shadowColor: Colors.black.withValues(alpha: 0.08),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
              ),
          ]
        )
      ),
    );
  }

  Widget _resumoDoDia({
    required int total,
    required int agendados,
    required int concluidos,
  }) {
    Widget item(int valor, String rotulo) => Column(
      children: [
        Text(
          valor.toString(),
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        Text(rotulo, style: TextStyle(color: Colors.grey.shade600)),
      ],
    );

    Widget divisor() => SizedBox(
      height: 30,
      width: 1,
      child: Container(color: Colors.grey.shade300),
    );

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200, width: 1),
        boxShadow: [
          BoxShadow(color: corRoxo.withValues(alpha: 0.15), blurRadius: 12),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          item(total, 'Total do dia'),
          divisor(),
          item(agendados, 'Agendados'),
          divisor(),
          item(concluidos, 'Concluídos'),
        ],
      ),
    );
  }

  Widget _cardAtendimento(AtendimentoModel atendimento) {
    final (corStatus, fundoStatus, textoStatus) = switch (atendimento.status) {
      'concluido' => (Colors.green.shade700, Colors.green.shade50, 'Concluído'),
      _ => (Colors.orange.shade800, Colors.orange.shade50, 'Agendado'),
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Horário + status
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(Icons.access_time, size: 16, color: corMelancia),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  _formatarHora(atendimento.data),
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: corMelancia,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: fundoStatus,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(width: 4),
                    Text(
                      textoStatus,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: corStatus,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Nome da cliente
          Text(
            atendimento.nomeCliente,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 2),

          // Tempo estimado
          Text(
            'Tempo estimado: ${_formatarDuracaoEstimada(atendimento.duracaoEstimada)}',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 10),

          // Procedimentos
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: atendimento.procedimentos
                .map(
                  (p) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: corRoxo.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      p.descricao,
                      style: TextStyle(
                        fontSize: 13,
                        color: corRoxo,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 10),

          EnderecoAtendimento(
            endereco: atendimento.enderecoCliente,
            localizacao: atendimento.localizacao,
          ),
          const SizedBox(height: 12),
          DivisorPontilhado(color: corRosaClaro),
          const SizedBox(height: 12),

          // Valor total + ações
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'VALOR TOTAL',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    Text(
                      _formatarValor(
                        atendimento.valorRecebido ??
                            atendimento.valorTotalPrevisto,
                      ),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
              ),
              if (atendimento.status != 'concluido') ...[
                BotaoAcao(
                  icone: Icons.edit,
                  cor: corRoxo,
                  dica: 'Editar',
                  onPressed: () => _editarAtendimento(atendimento),
                ),
                const SizedBox(width: 10),
              ],
              BotaoAcao(
                icone: Icons.delete_outline,
                cor: const Color(0xFFD83C58),
                dica: 'Excluir',
                onPressed: () => _confirmarExclusao(atendimento),
              ),
              if (atendimento.status == 'agendado') ...[
                const SizedBox(width: 10),
                FilledButton(
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) =>
                          ConfirmacaoAtendimentoPage(atendimento: atendimento),
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: corRoxo,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  child: const Text('Concluir'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
