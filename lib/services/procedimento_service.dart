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

  Future<bool> existeDescricaoAtiva({
    required String idUsuario,
    required String descricao,
    String? idProcedimentoAtual,
  }) async {
    try {
      final snapshot = await procedimentos
          .where('ativo', isEqualTo: true)
          .where('id_usuario', isEqualTo: idUsuario)
          .where('descricao', isEqualTo: descricao.trim())
          .limit(1)
          .get();

      return snapshot.docs.any((doc) => doc.id != idProcedimentoAtual);
    } on FirebaseException catch (erro) {
      throw AppException(
        _mensagemFirebase(erro.code, 'verificar o procedimento'),
      );
    }
  }

  Future<void> adicionarProcedimento(ProcedimentoModel procedimento) async {
    try {
      await procedimentos.add({
        ...procedimento.toMap(),
        'criado_em': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (erro) {
      throw AppException(_mensagemFirebase(erro.code, 'adicionar'));
    }
  }

  // Implementa um soft delete modificando apenas o valor do campo 'ativo' para
  // não precisar excluir atendimentos em cascata.
  Future<void> excluirProcedimento(String idProcedimento) async {
    if (idProcedimento.isEmpty) {
      throw const AppException('Procedimento inválido.');
    }

    try {
      await procedimentos.doc(idProcedimento).update({'ativo': false});
    } on FirebaseException catch (erro) {
      throw AppException(_mensagemFirebase(erro.code, 'excluir'));
    }
  }

  Future<void> editarProcedimento(ProcedimentoModel procedimento) async {
    if (procedimento.id == null || procedimento.id!.isEmpty) {
      throw const AppException('Procedimento inválido.');
    }

    try {
      await procedimentos.doc(procedimento.id).update({
        'descricao': procedimento.descricao.trim(),
        'preco': procedimento.preco,
        'duracao_estimada': procedimento.duracaoEstimada,
      });
    } on FirebaseException catch (erro) {
      throw AppException(_mensagemFirebase(erro.code, 'editar'));
    }
  }

  String _mensagemFirebase(String codigo, String operacao) {
    return switch (codigo) {
      'permission-denied' =>
        'Você não tem permissão para $operacao este procedimento.',
      'network-request-failed' => 'Verifique sua conexão com a internet.',
      'unavailable' => 'O serviço está temporariamente indisponível.',
      'not-found' => 'O procedimento não foi encontrado.',
      'unauthenticated' => 'Sua sessão expirou. Faça login novamente.',
      'deadline-exceeded' => 'A operação demorou muito. Tente novamente.',
      _ => 'Não foi possível $operacao este procedimento.',
    };
  }
}

class AppException implements Exception {
  final String mensagem;

  const AppException(this.mensagem);

  @override
  String toString() => mensagem;
}
