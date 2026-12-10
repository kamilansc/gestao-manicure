import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_manicure/controllers/despesa_controller.dart';
import 'package:gestao_manicure/models/despesa_model.dart';
import 'package:gestao_manicure/services/despesa_service.dart';

class ServiceTeste extends DespesaService {
  DateTime? inicioRecebido;
  DateTime? fimRecebido;
  String? usuarioRecebido;
  DespesaModel? salva;

  @override
  Stream<List<DespesaModel>> carregarDespesas({
    required String idUsuario,
    required DateTime inicio,
    required DateTime fim,
  }) {
    usuarioRecebido = idUsuario;
    inicioRecebido = inicio;
    fimRecebido = fim;
    return Stream.value([]);
  }

  @override
  Future<void> adicionarDespesa(DespesaModel despesa) async {
    salva = despesa;
  }

  @override
  Future<void> atualizarDespesa(DespesaModel despesa) async {
    salva = despesa;
  }
}

void main() {
  test('permite cadastrar e editar despesas de anos anteriores', () async {
    final service = ServiceTeste();
    final controller = DespesaController(service: service);
    for (final id in [null, 'existente']) {
      await controller.salvarDespesa(
        id: id,
        idUsuario: 'usuario',
        descricao: 'Luvas',
        categoria: 'Materiais',
        valor: 45,
        data: DateTime(2020, 2, 29),
      );
      expect(service.salva!.data, DateTime(2020, 2, 29));
      expect(service.salva!.id, id);
    }
  });

  test('rejeita amanhã sem gravar', () async {
    final service = ServiceTeste();
    final controller = DespesaController(service: service);
    final hoje = DateTime.now();
    await expectLater(
      controller.salvarDespesa(
        idUsuario: 'usuario',
        descricao: 'Luvas',
        categoria: 'Materiais',
        valor: 45,
        data: DateTime(hoje.year, hoje.month, hoje.day + 1),
      ),
      throwsArgumentError,
    );
    expect(service.salva, isNull);
  });
}
