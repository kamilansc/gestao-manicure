import '../models/procedimento_model.dart';
import '../services/procedimento_service.dart';

class ProcedimentoController {
  final ProcedimentoService _service = ProcedimentoService();

  Stream<List<ProcedimentoModel>> carregarProcedimentos(String idUsuario) {
    return _service.carregarProcedimentos(idUsuario);
  }

  Future<bool> existeDescricaoAtiva({
    required String idUsuario,
    required String descricao,
    String? idProcedimentoAtual,
  }) {
    return _service.existeDescricaoAtiva(
      idUsuario: idUsuario,
      descricao: descricao,
      idProcedimentoAtual: idProcedimentoAtual,
    );
  }

  Future<void> adicionarProcedimento(ProcedimentoModel procedimento) async {
    await _service.adicionarProcedimento(procedimento);
  }

  Future<void> excluirProcedimento(String idProcedimento) async {
    await _service.excluirProcedimento(idProcedimento);
  }

  Future<void> editarProcedimento(ProcedimentoModel procedimento) async {
    await _service.editarProcedimento(procedimento);
  }
}
