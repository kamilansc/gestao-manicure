import 'package:cloud_firestore/cloud_firestore.dart';

class ProcedimentoModel {
  final String? id;
  final String idUsuario;
  final String descricao;
  final double preco;
  final bool ativo;
  final int duracaoEstimada; // duração estimada em minutos
  final DateTime? criadoEm;

  ProcedimentoModel({
    this.id,
    required this.idUsuario,
    this.ativo = true,
    this.criadoEm,
    required this.descricao,
    required this.preco,
    required this.duracaoEstimada,
  });

  Map<String, dynamic> toMap() {
    return {
      'id_usuario': idUsuario,
      'descricao': descricao,
      'preco': preco,
      'ativo': ativo,
      'duracao_estimada': duracaoEstimada,
    };
  }

  factory ProcedimentoModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ProcedimentoModel(
      id: doc.id,
      idUsuario: data['id_usuario'] ?? '',
      descricao: data['descricao'],
      preco: (data['preco']).toDouble(),
      ativo: data['ativo'] ?? true,
      duracaoEstimada: (data['duracao_estimada']) as int,
      criadoEm: (data['criado_em'] as Timestamp?)?.toDate(),
    );
  }
}
