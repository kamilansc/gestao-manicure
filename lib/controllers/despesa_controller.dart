import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/despesa_model.dart';

class DespesaController {
  final CollectionReference _despesas = FirebaseFirestore.instance.collection(
    'despesas',
  );

  Stream<List<DespesaModel>> carregarDespesas({required String idUsuario}) {
    final hoje = DateTime.now();
    final inicio = DateTime(hoje.year, hoje.month);
    final fim = DateTime(hoje.year, hoje.month + 1);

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
}
