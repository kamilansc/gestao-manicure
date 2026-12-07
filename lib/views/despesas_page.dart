import 'package:flutter/material.dart';
import 'package:gestao_manicure/widgets/mensagem_estado_tela.dart';

import '../models/despesa_model.dart';
import '../widgets/cabecalho.dart';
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
                          (despesa) => _CardDespesa(despesa: despesa),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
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

class _CardDespesa extends StatelessWidget {
  final Color corMelancia = const Color.fromARGB(255, 252, 108, 133);
  final Color corTextoCategoria = const Color(0xFF8265D5);
  final Color corFundoCategoria = const Color(0xFFF2EDFC);
  final DespesaModel despesa;

  const _CardDespesa({required this.despesa});

  @override
  Widget build(BuildContext context) {
    final dia = despesa.data.day.toString().padLeft(2, '0');
    final mes = despesa.data.month.toString().padLeft(2, '0');
    final dataFormatada = '$dia/$mes/${despesa.data.year}';

    final valorFormatado = despesa.valor
        .toStringAsFixed(2)
        .replaceAll('.', ',');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  despesa.descricao,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      dataFormatada,
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 12,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: corFundoCategoria,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        despesa.categoria,
                        style: TextStyle(
                          color: corTextoCategoria,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '- R\$ $valorFormatado',
            style: TextStyle(
              color: corMelancia,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
