import '../models/atendimento_model.dart';
import '../models/despesa_model.dart';

/// Resumo financeiro de um mês: entradas (atendimentos concluídos) e
/// saídas (despesas cadastradas).
class ResumoFinanceiro {
  final double entradas;
  final double saidas;
  final int qtdAtendimentos;
  final int qtdDespesas;

  const ResumoFinanceiro({
    required this.entradas,
    required this.saidas,
    required this.qtdAtendimentos,
    required this.qtdDespesas,
  });

  double get lucro => entradas - saidas;

  /// Margem de lucro sobre as entradas, em %. Null quando não há entradas.
  double? get margemLucro => entradas > 0 ? lucro / entradas * 100 : null;

  /// Quanto das entradas foi consumido pelas despesas, em %.
  /// Null quando não há entradas.
  double? get percentualGasto => entradas > 0 ? saidas / entradas * 100 : null;
}

class FinanceiroController {
  ResumoFinanceiro calcularResumo({
    required List<AtendimentoModel> atendimentos,
    required List<DespesaModel> despesas,
  }) {
    final concluidos = atendimentos
        .where((atendimento) => atendimento.status == 'concluido')
        .toList();

    // Atendimentos marcados como concluídos na criação (horário no passado)
    // não têm valor recebido: nesse caso vale o total dos procedimentos.
    final entradas = concluidos.fold<double>(
      0,
      (soma, atendimento) =>
          soma + (atendimento.valorRecebido ?? atendimento.valorTotalPrevisto),
    );
    final saidas = despesas.fold<double>(
      0,
      (soma, despesa) => soma + despesa.valor,
    );

    return ResumoFinanceiro(
      entradas: entradas,
      saidas: saidas,
      qtdAtendimentos: concluidos.length,
      qtdDespesas: despesas.length,
    );
  }

  // ---------- Formatação ----------

  /// Valor em reais: "R$ 80,00" ou "-R$ 80,00".
  String formatarMoeda(double valor) {
    final sinal = valor < 0 ? '-' : '';
    return '${sinal}R\$ ${valor.abs().toStringAsFixed(2).replaceAll('.', ',')}';
  }

  /// Percentual com uma casa decimal: "35,2%".
  String formatarPercentual(double valor) =>
      '${valor.toStringAsFixed(1).replaceAll('.', ',')}%';

  /// Mês atual por extenso: "Dezembro 2026".
  String mesAtual() {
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
    final hoje = DateTime.now();
    return '${meses[hoje.month - 1]} ${hoje.year}';
  }
}
