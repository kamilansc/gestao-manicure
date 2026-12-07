import '../models/despesa_model.dart';
import '../services/despesa_service.dart';

class DespesaController {
  final DespesaService _service = DespesaService();

  Stream<List<DespesaModel>> carregarDespesas({required String idUsuario}) {
    final hoje = DateTime.now();
    final inicio = DateTime(hoje.year, hoje.month);
    final fim = DateTime(hoje.year, hoje.month + 1);

    return _service.carregarDespesas(
      idUsuario: idUsuario,
      inicio: inicio,
      fim: fim,
    );
  }

  double calcularTotal(List<DespesaModel> despesas) {
    return despesas.fold<double>(0, (soma, despesa) => soma + despesa.valor);
  }

  Future<void> adicionarDespesa({
    required String idUsuario,
    required String descricao,
    required String categoria,
    required double valor,
    required DateTime data,
  }) async {
    if (descricao.trim().isEmpty || categoria.trim().isEmpty) {
      throw ArgumentError('Informe a descrição e a categoria.');
    }

    if (!valor.isFinite || valor <= 0) {
      throw ArgumentError('Informe um valor maior que zero.');
    }

    final hoje = DateTime.now();
    final inicioMes = DateTime(hoje.year, hoje.month, 1);
    final amanha = DateTime(hoje.year, hoje.month, hoje.day + 1);

    if (data.isBefore(inicioMes) || !data.isBefore(amanha)) {
      throw ArgumentError('Selecione uma data deste mês até hoje.');
    }

    final despesa = DespesaModel(
      idUsuario: idUsuario,
      descricao: descricao.trim(),
      categoria: categoria.trim(),
      valor: valor,
      data: data,
    );

    await _service.adicionarDespesa(despesa);
  }
}
