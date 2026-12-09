import 'package:flutter/material.dart';

import '../models/despesa_model.dart';
import 'divisor_pontilhado.dart';
import 'botao_acao.dart';

class CardDespesa extends StatelessWidget {
  final DespesaModel despesa;
  final VoidCallback onEditar;
  final VoidCallback onExcluir;
  final bool excluindo;

  const CardDespesa({
    super.key,
    required this.despesa,
    required this.onEditar,
    required this.onExcluir,
    this.excluindo = false,
  });

  @override
  Widget build(BuildContext context) {
    final dia = despesa.data.day.toString().padLeft(2, '0');
    final mes = despesa.data.month.toString().padLeft(2, '0');
    final valor = despesa.valor.toStringAsFixed(2).replaceAll('.', ',');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(15, 16, 12, 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$dia/$mes/${despesa.data.year}',
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      despesa.descricao,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3EEFF),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      despesa.categoria,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF9B7BEA),
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const DivisorPontilhado(color: Color(0xFFF0E3E9)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'R\$ $valor',
                    style: const TextStyle(
                      color: Color(0xFFDC6989),
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              BotaoAcao(
                dica: 'Editar despesa',
                icone: Icons.edit,
                cor: const Color(0xFF9B7BEA),
                onPressed: excluindo ? null : onEditar,
              ),
              const SizedBox(width: 10),
              BotaoAcao(
                dica: 'Excluir despesa',
                icone: Icons.delete_outline,
                cor: const Color(0xFFD83C58),
                onPressed: excluindo ? null : onExcluir,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
