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
}
