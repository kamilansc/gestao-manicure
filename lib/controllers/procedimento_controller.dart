import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gestao_manicure/models/procedimento_model.dart';

class ProcedimentoController {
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
