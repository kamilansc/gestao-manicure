import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gestao_manicure/models/procedimento_model.dart';

class ProcedimentoController {
  final CollectionReference _procedimentos = FirebaseFirestore.instance
      .collection('procedimentos');

  Stream<List<ProcedimentoModel>> carregarTodos() {
  return _procedimentos
      .where('ativo', isEqualTo: true)
      .orderBy('descricao')
      .snapshots()
      .map(
        (snapshot) => snapshot.docs
            .map((doc) => ProcedimentoModel.fromFirestore(doc))
            .toList(),
      );
 }
}