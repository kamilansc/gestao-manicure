import 'package:flutter/material.dart';
import 'package:gestao_manicure/widgets/mensagem_estado_tela.dart';

import '../models/despesa_model.dart';
import '../widgets/cabecalho.dart';
import '../widgets/card_despesa.dart';
import '../controllers/auth_controller.dart';
import '../controllers/despesa_controller.dart';
import 'nova_despesa_page.dart';

class DespesasPage extends StatefulWidget {
  const DespesasPage({super.key});

  @override
  State<DespesasPage> createState() => _DespesasPageState();
}

class _DespesasPageState extends State<DespesasPage> {
  final Color corRoxo = const Color.fromARGB(255, 155, 123, 234);
  final Color corRoxoEscuro = const Color(0xFF8265D5);

  final DespesaController _controller = DespesaController();
  late final Stream<List<DespesaModel>> _despesasStream;
  final Set<String> _excluindoIds = {};

  @override
  void initState() {
    super.initState();

    final usuario = AuthController().usuarioAtual!;

    _despesasStream = _controller.carregarDespesas(idUsuario: usuario.uid);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<DespesaModel>>(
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
              rotulo: 'MÊS ATUAL',
              titulo: 'Gastos & Materiais',
              dicaBotao: 'Adicionar despesa',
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
    final totalFormatado = total.toStringAsFixed(2).replaceAll('.', ',');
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
                  'R\$ $totalFormatado',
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
