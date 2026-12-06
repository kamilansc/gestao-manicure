import '../models/procedimento_model.dart';
import '../services/procedimento_service.dart';

class ProcedimentoController {
  final ProcedimentoService _service = ProcedimentoService();

  Stream<List<ProcedimentoModel>> carregarProcedimentos(
    String idUsuario,
  ) {
    return _service.carregarProcedimentos(idUsuario);
  }
}
// Future<void> adicionarProcedimentoTeste() async {
//   final procedimento = ProcedimentoModel(
//     descricao: 'Spá dos pés',
//     preco: 50.0,
//     duracaoEstimada: 40,
//   );

//   await procedimentos.add({
//     ...procedimento.toMap(),
//     'criado_em': FieldValue.serverTimestamp(),
//   });
// }
