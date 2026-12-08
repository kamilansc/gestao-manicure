import '../models/atendimento_model.dart';
import '../models/procedimento_model.dart';
import '../services/atendimento_service.dart';
import 'procedimento_controller.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

/// Procedimento como está na tela de confirmação: o valor ainda é o texto
/// digitado e `realizado` indica se a caixa está marcada.
typedef ItemConfirmacao = ({
  String idProcedimento,
  String descricao,
  String valor,
  bool realizado,
});

class AtendimentoController {
  final AtendimentoService _service = AtendimentoService();
  final ProcedimentoController _procedimentoController =
      ProcedimentoController();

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

  // ---------- Confirmação do atendimento ----------

  /// Procedimentos ativos do usuário que ainda não estão no atendimento.
  Stream<List<ProcedimentoModel>> carregarProcedimentosDisponiveis({
    required String idUsuario,
    required Set<String> idsNoAtendimento,
  }) {
    return _procedimentoController
        .carregarProcedimentos(idUsuario)
        .map(
          (procedimentos) => procedimentos
              .where((p) => !idsNoAtendimento.contains(p.id))
              .toList(),
        );
  }

  /// Converte o texto digitado ("35", "35,50" ou "35.50") em número.
  double? converterValor(String texto) {
    return double.tryParse(texto.trim().replaceAll(',', '.'));
  }

  /// Retorna a mensagem de erro do valor digitado, ou null se for válido.
  String? validarValor(String texto) {
    final valor = converterValor(texto);

    if (valor == null || !valor.isFinite || valor <= 0) {
      return 'Informe um valor maior que zero.';
    }
    return null;
  }

  /// Retorna a mensagem de erro se nenhum procedimento estiver marcado.
  String? validarSelecao(List<ItemConfirmacao> itens) {
    if (!itens.any((item) => item.realizado)) {
      return 'Marque pelo menos um procedimento realizado.';
    }
    return null;
  }

  /// Soma os procedimentos marcados; valores inválidos contam como zero.
  double calcularTotal(List<ItemConfirmacao> itens) {
    return itens
        .where((item) => item.realizado)
        .fold<double>(
          0,
          (soma, item) => soma + (converterValor(item.valor) ?? 0),
        );
  }

  /// Valida os itens, exclui os desmarcados e grava o atendimento como
  /// concluído com o total em `valor_recebido`.
  Future<void> confirmarAtendimento({
    required String idAtendimento,
    required List<ItemConfirmacao> itens,
  }) async {
    final erroSelecao = validarSelecao(itens);
    if (erroSelecao != null) throw ArgumentError(erroSelecao);

    // Procedimentos desmarcados são excluídos do atendimento.
    final realizados = itens.where((item) => item.realizado).toList();

    for (final item in realizados) {
      final erroValor = validarValor(item.valor);
      if (erroValor != null) {
        throw ArgumentError('${item.descricao}: $erroValor');
      }
    }

    final procedimentos = realizados
        .map(
          (item) => ItemProcedimentoAtendimento(
            idProcedimento: item.idProcedimento,
            descricao: item.descricao,
            valorAplicado: converterValor(item.valor)!,
          ),
        )
        .toList();

    final valorRecebido = procedimentos.fold<double>(
      0,
      (soma, item) => soma + item.valorAplicado,
    );

    await _service.confirmarAtendimento(
      idAtendimento: idAtendimento,
      procedimentos: procedimentos,
      valorRecebido: valorRecebido,
    );
  }

  // ---------- Formatação ----------

  /// Valor para o campo de edição: "35" ou "35,50".
  String formatarValorCampo(double valor) {
    if (valor == valor.roundToDouble()) return valor.toStringAsFixed(0);
    return valor.toStringAsFixed(2).replaceAll('.', ',');
  }

  /// Valor em reais: "R\$ 80,00".
  String formatarMoeda(double valor) =>
      'R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')}';

  /// Horário no formato "14:00".
  String formatarHora(DateTime data) {
    final hora = data.hour.toString().padLeft(2, '0');
    final minuto = data.minute.toString().padLeft(2, '0');
    return '$hora:$minuto';
  }
}
