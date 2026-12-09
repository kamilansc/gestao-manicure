import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/despesa_model.dart';

class DespesaService {
  late final CollectionReference _despesas = FirebaseFirestore.instance
      .collection('despesas');

  Stream<List<DespesaModel>> carregarDespesas({
    required String idUsuario,
    required DateTime inicio,
    required DateTime fim,
  }) {
    return _despesas
        .where('id_usuario', isEqualTo: idUsuario)
        .where('data', isGreaterThanOrEqualTo: Timestamp.fromDate(inicio))
        .where('data', isLessThan: Timestamp.fromDate(fim))
        .orderBy('data', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => DespesaModel.fromFirestore(doc))
              .toList(),
        );
  }

  Future<void> adicionarDespesa(DespesaModel despesa) async {
    await _despesas.add(despesa.toMap());
  }

  Future<void> atualizarDespesa(DespesaModel despesa) async {
    final dados = despesa.toMap()..remove('id_usuario');
    await _despesas.doc(despesa.id!).update(dados);
  }

  Future<void> excluirDespesa(String id) async {
    await _despesas.doc(id).delete();
  }
}
