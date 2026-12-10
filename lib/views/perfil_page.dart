import '../utils/formatadores.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gestao_manicure/controllers/atendimento_controller.dart';
import 'package:gestao_manicure/controllers/auth_controller.dart';
import 'package:gestao_manicure/controllers/despesa_controller.dart';
import 'package:gestao_manicure/controllers/financeiro_controller.dart';
import 'package:gestao_manicure/models/atendimento_model.dart';
import 'package:gestao_manicure/models/despesa_model.dart';
import 'package:gestao_manicure/widgets/botao_acao.dart';
import 'package:gestao_manicure/widgets/divisor_pontilhado.dart';
import 'package:gestao_manicure/widgets/mensagem_estado_tela.dart';

class PerfilPage extends StatefulWidget {
  const PerfilPage({super.key});

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  final Color corMelancia = const Color.fromARGB(255, 252, 108, 133);
  final Color corRoxo = const Color.fromARGB(255, 155, 123, 234);
  final Color corRoxoEscuro = const Color(0xFF8265D5);
  final Color corRosaClaro = const Color.fromARGB(255, 240, 227, 233);
  final Color corEntrada = Colors.green.shade700;
  final Color corSaida = const Color(0xFFD83C58);

  final AuthController _authController = AuthController();
  final FinanceiroController _controller = FinanceiroController();

  late final Stream<User?> _perfilStream;
  late final Stream<List<AtendimentoModel>> _atendimentosStream;
  late final Stream<List<DespesaModel>> _despesasStream;

  @override
  void initState() {
    super.initState();
    final idUsuario = _authController.usuarioAtual!.uid;

    _perfilStream = _authController.perfilMudou;
    _atendimentosStream = AtendimentoController().carregarAtendimentosDoMes(
      idUsuario: idUsuario,
    );
    _despesasStream = DespesaController().carregarDespesas(
      idUsuario: idUsuario,
    );
  }

  /// Desloga o usuário. O main.dart escuta o estado de autenticação
  /// e troca automaticamente para a tela de login.
  Future<void> _sair() async {
    Navigator.of(context).popUntil((rota) => rota.isFirst);
    await _authController.sair();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: _cabecalhoPerfil(),
            ),
            // Linha discreta separando o perfil do resumo financeiro.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Divider(height: 1, color: Colors.grey.shade200),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _painelFinanceiro(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Perfil ----------

  Widget _cabecalhoPerfil() {
    return StreamBuilder<User?>(
      stream: _perfilStream,
      initialData: _authController.usuarioAtual,
      builder: (context, snapshot) {
        final nome = _authController.nomeDoUsuario(snapshot.data);

        return SafeArea(
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: corMelancia,
                ),
                child: Text(
                  _authController.inicialDoNome(nome),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  nome,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              BotaoAcao(
                icone: Icons.logout,
                cor: corSaida,
                dica: 'Sair',
                onPressed: _sair,
              ),
            ],
          ),
        );
      },
    );
  }

  // ---------- Painel financeiro ----------

  Widget _painelFinanceiro() {
    return StreamBuilder<List<AtendimentoModel>>(
      stream: _atendimentosStream,
      builder: (context, snapshotAtendimentos) {
        return StreamBuilder<List<DespesaModel>>(
          stream: _despesasStream,
          builder: (context, snapshotDespesas) {
            if (snapshotAtendimentos.hasError || snapshotDespesas.hasError) {
              return MensagemEstadoTela(
                mensagem:
                    'Erro ao carregar o resumo financeiro:\n'
                    '${snapshotAtendimentos.error ?? snapshotDespesas.error}',
                tipo: TipoMensagemEstadoTela.erro,
              );
            }

            if (!snapshotAtendimentos.hasData || !snapshotDespesas.hasData) {
              return Center(
                child: CircularProgressIndicator(color: corMelancia),
              );
            }

            final resumo = _controller.calcularResumo(
              atendimentos: snapshotAtendimentos.data!,
              despesas: snapshotDespesas.data!,
            );

            return ListView(
              padding: const EdgeInsets.only(bottom: 16),
              children: [
                _cabecalhoResumo(),
                const SizedBox(height: 12),
                _cardLucro(resumo),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _cardIndicador(
                        titulo: 'Entradas',
                        valor: resumo.entradas,
                        detalhe:
                            '${resumo.qtdAtendimentos} '
                            '${resumo.qtdAtendimentos == 1 ? 'atendimento' : 'atendimentos'}',
                        icone: Icons.trending_up,
                        cor: corEntrada,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _cardIndicador(
                        titulo: 'Saídas',
                        valor: resumo.saidas,
                        detalhe:
                            '${resumo.qtdDespesas} '
                            '${resumo.qtdDespesas == 1 ? 'despesa' : 'despesas'}',
                        icone: Icons.trending_down,
                        cor: corSaida,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _cardComparativo(resumo),
              ],
            );
          },
        );
      },
    );
  }

  Widget _cabecalhoResumo() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Resumo Financeiro',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        Text(
          _controller.mesAtual(),
          style: const TextStyle(color: Colors.grey),
        ),
      ],
    );
  }

  Widget _cardLucro(ResumoFinanceiro resumo) {
    final margem = resumo.margemLucro;
    final positivo = resumo.lucro >= 0;
    final textoMargem = margem == null
        ? 'Sem entradas no mês'
        : '${_controller.formatarPercentual(margem)} de margem';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [corRoxoEscuro, corRoxo]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Título à esquerda e margem à direita, acima do ícone.
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Lucro do Mês',
                  style: TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      positivo ? Icons.trending_up : Icons.trending_down,
                      color: Colors.white,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      textoMargem,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    formatarMoeda(resumo.lucro),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.savings_outlined, color: Colors.white, size: 32),
            ],
          ),
        ],
      ),
    );
  }

  /// Card branco de entradas ou saídas, com ícone, valor e quantidade.
  Widget _cardIndicador({
    required String titulo,
    required double valor,
    required String detalhe,
    required IconData icone,
    required Color cor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _decoracaoCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: cor.withValues(alpha: 0.1),
                  border: Border.all(color: cor.withValues(alpha: 0.25)),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icone, color: cor, size: 21),
              ),
              const SizedBox(width: 8),
              Text(
                titulo,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatarMoeda(valor),
              style: TextStyle(
                color: cor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            detalhe,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  /// Gráfico de barras comparando entradas e saídas do mês.
  Widget _cardComparativo(ResumoFinanceiro resumo) {
    final maior = resumo.entradas > resumo.saidas
        ? resumo.entradas
        : resumo.saidas;
    double proporcao(double valor) => maior > 0 ? valor / maior : 0;

    final percentualGasto = resumo.percentualGasto;
    final conclusao = percentualGasto == null
        ? resumo.saidas > 0
              ? 'Ainda não há entradas para cobrir as despesas do mês.'
              : 'Nenhuma movimentação registrada neste mês.'
        : 'As despesas consumiram '
              '${_controller.formatarPercentual(percentualGasto)} '
              'das suas entradas.';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _decoracaoCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Entradas x Saídas',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          _barra(
            rotulo: 'Entradas',
            valor: resumo.entradas,
            proporcao: proporcao(resumo.entradas),
            cor: corEntrada,
          ),
          const SizedBox(height: 14),
          _barra(
            rotulo: 'Saídas',
            valor: resumo.saidas,
            proporcao: proporcao(resumo.saidas),
            cor: corSaida,
          ),
          const SizedBox(height: 16),
          DivisorPontilhado(color: corRosaClaro),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, size: 16, color: corRoxo),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  conclusao,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _barra({
    required String rotulo,
    required double valor,
    required double proporcao,
    required Color cor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                rotulo,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
            ),
            Text(
              formatarMoeda(valor),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: cor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: proporcao.clamp(0, 1),
          minHeight: 10,
          borderRadius: BorderRadius.circular(10),
          color: cor,
          backgroundColor: cor.withValues(alpha: 0.1),
        ),
      ],
    );
  }

  BoxDecoration _decoracaoCard() {
    return BoxDecoration(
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
    );
  }
}
