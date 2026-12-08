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

  Future<void> adicionarProcedimento(ProcedimentoModel procedimento) async {
    try {
      await procedimentos.add({
        ...procedimento.toMap(),
        'criado_em': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (erro) {
      throw AppException(_mensagemFirebase(erro.code));
    }
  }

  String _mensagemFirebase(String codigo) => switch (codigo) {
    'permission-denied' =>
      'Você não tem permissão para cadastrar este procedimento.',
    'network-request-failed' => 'Verifique sua conexão com a internet.',
    'unavailable' => 'O serviço está temporariamente indisponível.',
    _ => 'Não foi possível cadastrar o procedimento.',
  };
}

class AppException implements Exception {
  final String mensagem;

  const AppException(this.mensagem);

  @override
  String toString() => mensagem;
}
