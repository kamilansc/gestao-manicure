import '../utils/formatadores.dart';

import 'package:flutter/material.dart';
import 'package:gestao_manicure/widgets/mensagem_estado_tela.dart';

import '../models/despesa_model.dart';
import '../widgets/cabecalho.dart';
import '../widgets/card_despesa.dart';
import '../controllers/auth_controller.dart';
import '../controllers/despesa_controller.dart';
import 'nova_despesa_page.dart';
import '../widgets/calendario_agenda.dart';

class DespesasPage extends StatefulWidget {
  const DespesasPage({super.key});

  @override
  State<DespesasPage> createState() => _DespesasPageState();
}

class _DespesasPageState extends State<DespesasPage> {
  final Color corRoxo = const Color.fromARGB(255, 155, 123, 234);
  final Color corRoxoEscuro = const Color(0xFF8265D5);

  final DespesaController _controller = DespesaController();
  late Stream<List<DespesaModel>> _despesasStream;
  DateTime _dataSelecionada = DateTime.now();
  final Set<String> _excluindoIds = {};

  @override
  void initState() {
    super.initState();
    _carregarDespesas();
  }

  void _carregarDespesas() {
    final usuario = AuthController().usuarioAtual!;

    _despesasStream = _controller.carregarDespesas(
      idUsuario: usuario.uid,
      mes: _dataSelecionada,
    );
  }

  void _selecionarData(DateTime data) {
    final mesmoMes =
        data.year == _dataSelecionada.year &&
        data.month == _dataSelecionada.month;

    setState(() {
      _dataSelecionada = data;

      if (!mesmoMes) {
        _carregarDespesas();
      }
    });
  }

  void _abrirCalendario() {
    final usuario = AuthController().usuarioAtual!;

    var streamCalendario = _controller.carregarDespesas(
      idUsuario: usuario.uid,
      mes: _dataSelecionada,
    );

    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.9,
          ),
          child: StatefulBuilder(
            builder: (context, atualizarCalendario) {
              return StreamBuilder<List<DespesaModel>>(
                stream: streamCalendario,
                builder: (context, snapshot) {
                  final despesas =
                      snapshot.connectionState == ConnectionState.active &&
                          !snapshot.hasError
                      ? snapshot.data ?? <DespesaModel>[]
                      : <DespesaModel>[];

                  final dias = _controller.extrairDiasComDespesa(despesas);

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (snapshot.hasError)
                        const Padding(
                          padding: EdgeInsets.all(12),
                          child: Text(
                            'Não foi possível carregar as marcações.',
                          ),
                        ),
                      Flexible(
                        child: CalendarioAgenda(
                          rotulo: 'SUAS DESPESAS',
                          mostrarLegendaClientes: true,
                          textoLegenda: 'Com despesa',
                          dataSelecionada: _dataSelecionada,
                          diasComAtendimento: dias,
                          onMesAlterado: (mes) {
                            atualizarCalendario(() {
                              streamCalendario = _controller.carregarDespesas(
                                idUsuario: usuario.uid,
                                mes: mes,
                              );
                            });
                          },
                          onDataSelecionada: (data) {
                            _selecionarData(data);
                            Navigator.pop(context);
                          },
                          onVoltarParaHoje: () {
                            _selecionarData(DateTime.now());
                            Navigator.pop(context);
                          },
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  String _rotuloMes() {
    const meses = [
      'Janeiro',
      'Fevereiro',
      'Março',
      'Abril',
      'Maio',
      'Junho',
      'Julho',
      'Agosto',
      'Setembro',
      'Outubro',
      'Novembro',
      'Dezembro',
    ];

    return '${meses[_dataSelecionada.month - 1]} '
        '${_dataSelecionada.year}';
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<DespesaModel>>(
      key: ValueKey(DateTime(_dataSelecionada.year, _dataSelecionada.month)),
      stream: _despesasStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return MensagemEstadoTela(
            mensagem: 'Erro ao carregar despesas: \n${snapshot.error}',
            tipo: TipoMensagemEstadoTela.erro,
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final despesas = snapshot.data ?? [];

        return _conteudo(despesas);
      },
    );
  }

  Widget _conteudo(List<DespesaModel> despesas) {
    final total = _controller.calcularTotal(despesas);

    return SafeArea(
      child: Padding(
        padding: EdgeInsetsGeometry.all(16),
        child: Column(
          children: [
            CabecalhoPagina(
              rotulo: _rotuloMes(),
              titulo: 'Gastos & Materiais',
              dicaBotao: 'Adicionar despesa',
              dicaBotaoSecundario: 'Consultar outro mês',
              onBotaoSecundario: _abrirCalendario,
              onAdicionar: () {
                showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  builder: (context) => const NovaDespesaPage(),
                );
              },
            ),
            const SizedBox(height: 20),
            _resumoDoMes(total),
            const SizedBox(height: 24),
            _cabecalhoHistorico(despesas.length),
            const SizedBox(height: 12),
            Expanded(
              child: despesas.isEmpty
                  ? const MensagemEstadoTela(
                      mensagem: 'Nenhuma despesa neste mês.',
                    )
                  : ListView(
                      children: [
                        ...despesas.map(
                          (despesa) => CardDespesa(
                            despesa: despesa,
                            excluindo: _excluindoIds.contains(despesa.id),
                            onEditar: () => _editarDespesa(despesa),
                            onExcluir: () => _excluirDespesa(despesa),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _editarDespesa(DespesaModel despesa) {
    if (despesa.id == null) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => NovaDespesaPage(despesa: despesa),
    );
  }

  Future<void> _excluirDespesa(DespesaModel despesa) async {
    final id = despesa.id;
    if (id == null || _excluindoIds.contains(id)) return;

    final confirmou = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir despesa?'),
        content: Text(
          'Deseja excluir "${despesa.descricao}"? Essa ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFD83C58),
            ),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmou != true || !mounted) return;

    setState(() => _excluindoIds.add(id));
    try {
      await _controller.excluirDespesa(id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Despesa excluída com sucesso!')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível excluir a despesa. Tente novamente.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _excluindoIds.remove(id));
    }
  }

  Widget _resumoDoMes(double total) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [corRoxoEscuro, corRoxo]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total de Despesas do Mês',
                  style: TextStyle(color: Colors.white),
                ),
                SizedBox(height: 8),
                Text(
                  formatarMoeda(total),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.payments_outlined, color: Colors.white, size: 32),
        ],
      ),
    );
  }

  Widget _cabecalhoHistorico(int quantidade) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Histórico de Despesas',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        Text('$quantidade itens', style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}
