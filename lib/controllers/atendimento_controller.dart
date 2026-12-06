import '../models/atendimento_model.dart';
import '../services/atendimento_service.dart';

class AtendimentoController {
  final AtendimentoService _service = AtendimentoService();

  Stream<List<AtendimentoModel>> carregarAtendimentos({
    required String idUsuario,
    DateTime? dia,
  }) {
    final base = dia ?? DateTime.now();
    final inicio = DateTime(base.year, base.month, base.day);
    final fim = inicio.add(const Duration(days: 1));

    return _service.carregarAtendimentos(
      idUsuario: idUsuario,
      inicio: inicio,
      fim: fim,
    );
  }

  Future<void> adicionarAtendimento(AtendimentoModel atendimento) async {
    await _service.adicionarAtendimento(atendimento);
  }
}
