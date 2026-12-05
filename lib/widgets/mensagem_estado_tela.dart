import 'package:flutter/material.dart';

enum TipoMensagemEstadoTela { vazio, erro }

class MensagemEstadoTela extends StatelessWidget {
  const MensagemEstadoTela({
    super.key,
    required this.mensagem,
    this.tipo = TipoMensagemEstadoTela.vazio,
  });

  final String mensagem;
  final TipoMensagemEstadoTela tipo;

  @override
  Widget build(BuildContext context) {
    final cor = tipo == TipoMensagemEstadoTela.erro
        ? Theme.of(context).colorScheme.error
        : Colors.grey.shade600;

    return Center(
      child: Text(
        mensagem,
        textAlign: TextAlign.center,
        style: TextStyle(color: cor),
      ),
    );
  }
}
