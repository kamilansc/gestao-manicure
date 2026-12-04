import 'package:cloud_firestore/cloud_firestore.dart';

class DespesaModel {
  final String? id;
  final String descricao;
  final String categoria;
  final double valor;
  final DateTime data;
  final String idUsuario;

  DespesaModel({
    this.id,
    required this.descricao,
    required this.categoria,
    required this.valor,
    required this.data,
    required this.idUsuario,
  });

  Map<String, dynamic> toMap() {
    return {
      'descricao': descricao,
      'categoria': categoria,
      'valor': valor,
      'data': Timestamp.fromDate(data),
      'id_usuario': idUsuario,
    };
  }

  factory DespesaModel.fromFirestore(DocumentSnapshot doc) {
    final dataMap = doc.data() as Map<String, dynamic>;
    return DespesaModel(
      id: doc.id,
      descricao: dataMap['descricao'] ?? '',
      categoria: dataMap['categoria'] as String,
      valor: (dataMap['valor'] ?? 0).toDouble(),
      data: (dataMap['data'] as Timestamp).toDate(),
      idUsuario: dataMap['id_usuario'] as String,
    );
  }
}
