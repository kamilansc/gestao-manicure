import '../models/atendimento_model.dart';
import '../models/procedimento_model.dart';
import '../services/atendimento_service.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

class AtendimentoController {
  final AtendimentoService _service = AtendimentoService();

  Stream<List<AtendimentoModel>> carregarAtendimentos({
    required String idUsuario,
    DateTime? dia,
  }) {
    final base = dia ?? DateTime.now();
    final inicio = DateTime(base.year, base.month, base.day);
    final fim = inicio.add(const Duration(days: 1));

    return _service.carregarAtendimentos(
      idUsuario: idUsuario,
      inicio: inicio,
      fim: fim,
    );
  }

  Future<void> criarAgendamento({
    required String idUsuario,
    required String nomeCliente,
    required String enderecoCliente,
    GeoPoint? localizacao,
    required DateTime dataHorario,
    required List<ProcedimentoModel> procedimentos,
  }) async {
    final duracaoTotal = procedimentos.fold(
      0,
      (total, procedimento) => total + procedimento.duracaoEstimada,
    );

    final inicioNovo = dataHorario;
    final fimNovo = inicioNovo.add(Duration(minutes: duracaoTotal));

    final inicioDia = DateTime(
      dataHorario.year,
      dataHorario.month,
      dataHorario.day,
    );

    final fimDia = inicioDia.add(const Duration(days: 1));

    final atendimentosDoDia = await _service.buscarAtendimentosDoDia(
      idUsuario: idUsuario,
      inicio: inicioDia,
      fim: fimDia,
    );

    final existeConflito = atendimentosDoDia.any((atendimento) {
      if (atendimento.status == 'cancelado') {
        return false;
      }

      final inicioExistente = atendimento.data;
      final fimExistente = inicioExistente.add(
        Duration(minutes: atendimento.duracaoEstimada),
      );

      return inicioNovo.isBefore(fimExistente) &&
          fimNovo.isAfter(inicioExistente);
    });

    if (existeConflito) {
      throw Exception('Horário não disponível.');
    }

    final agora = DateTime.now();

    final agoraSemSegundos = DateTime(
      agora.year,
      agora.month,
      agora.day,
      agora.hour,
      agora.minute,
    );

    final atendimentoConcluido = dataHorario.isBefore(agoraSemSegundos);

    final itensProcedimentos = procedimentos.map((p) {
      return ItemProcedimentoAtendimento(
        idProcedimento: p.id!,
        descricao: p.descricao,
        valorAplicado: p.preco,
        realizado: true,
      );
    }).toList();

    final atendimento = AtendimentoModel(
      idUsuario: idUsuario,
      nomeCliente: nomeCliente,
      enderecoCliente: enderecoCliente,
      localizacao: localizacao,
      data: dataHorario,
      duracaoEstimada: duracaoTotal,
      status: atendimentoConcluido ? 'concluido' : 'agendado',
      procedimentos: itensProcedimentos,
    );

    await _service.adicionarAtendimento(atendimento);
  }
}
