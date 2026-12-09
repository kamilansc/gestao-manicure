import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/atendimento_model.dart';

class AtendimentoService {
  final CollectionReference _atendimentos = FirebaseFirestore.instance
      .collection('atendimentos');

  /// Busca os atendimentos do usuário informado no dia informado (padrão: hoje),
  /// ordenados por horário.
  /// Retorna um Stream para que a tela atualize em tempo real.
  Stream<List<AtendimentoModel>> carregarAtendimentos({
    required String idUsuario,
    required DateTime inicio,
    required DateTime fim,
  }) {
    return _atendimentos
        .where('id_usuario', isEqualTo: idUsuario)
        .where('data', isGreaterThanOrEqualTo: Timestamp.fromDate(inicio))
        .where('data', isLessThan: Timestamp.fromDate(fim))
        .orderBy('data')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AtendimentoModel.fromFirestore(doc))
              .toList(),
        );
  }

  Future<List<AtendimentoModel>> buscarAtendimentosDoDia({
    required String idUsuario,
    required DateTime inicio,
    required DateTime fim,
  }) async {
    final snapshot = await _atendimentos
        .where('id_usuario', isEqualTo: idUsuario)
        .where('data', isGreaterThanOrEqualTo: Timestamp.fromDate(inicio))
        .where('data', isLessThan: Timestamp.fromDate(fim))
        .get();

    return snapshot.docs
        .map((doc) => AtendimentoModel.fromFirestore(doc))
        .toList();
  }

  Future<void> adicionarAtendimento(AtendimentoModel atendimento) async {
    await _atendimentos.add(atendimento.toMap());
  }

  Future<void> atualizarAtendimento(AtendimentoModel atendimento) async {
    await _atendimentos.doc(atendimento.id).update(atendimento.toMap());
  }

  Future<void> excluirAtendimento(String idAtendimento) async {
    await _atendimentos.doc(idAtendimento).delete();
  }

  Future<void> confirmarAtendimento({
    required String idAtendimento,
    required List<ItemProcedimentoAtendimento> procedimentos,
    required double valorRecebido,
  }) async {
    await _atendimentos.doc(idAtendimento).update({
      'status': 'concluido',
      'valor_recebido': valorRecebido,
      'procedimentos': procedimentos.map((item) => item.toMap()).toList(),
    });
  }
}
