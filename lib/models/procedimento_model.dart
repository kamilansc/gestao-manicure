import 'package:cloud_firestore/cloud_firestore.dart';

class ProcedimentoModel {
  final String? id;
  final String descricao;
  final double preco;
  final bool ativo;

  ProcedimentoModel({
    this.id,
    required this.descricao,
    required this.preco,
    this.ativo = true,
  });

  Map<String, dynamic> toMap() {
    return {'descricao': descricao, 'preco': preco, 'ativo': ativo};
  }

  factory ProcedimentoModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ProcedimentoModel(
      id: doc.id,
      descricao: data['descricao'] ?? '',
      preco: (data['preco'] ?? 0).toDouble(),
      ativo: data['ativo'] ?? true,
    );
  }
}
