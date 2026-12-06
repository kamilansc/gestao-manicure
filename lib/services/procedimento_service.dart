import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gestao_manicure/models/procedimento_model.dart';

class ProcedimentoService {
  final CollectionReference procedimentos = FirebaseFirestore.instance
      .collection('procedimentos');

  Stream<List<ProcedimentoModel>> carregarProcedimentos(String idUsuario) {
    return procedimentos
        .where('ativo', isEqualTo: true)
        .where('id_usuario', isEqualTo: idUsuario)
        .orderBy('descricao')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ProcedimentoModel.fromFirestore(doc))
              .toList(),
        );
  }
}
