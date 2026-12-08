import 'package:flutter/material.dart';

/// Snack bar verde, para mensagens de sucesso.
SnackBar snackBarSucesso(String mensagem) =>
    _snackBar(mensagem, Colors.green.shade600, Icons.check_circle_outline);

/// Snack bar vermelha, para mensagens de erro.
SnackBar snackBarErro(String mensagem) =>
    _snackBar(mensagem, Colors.red.shade600, Icons.error_outline);

SnackBar _snackBar(String mensagem, Color cor, IconData icone) {
  return SnackBar(
    backgroundColor: cor,
    content: Row(
      children: [
        Icon(icone, color: Colors.white),
        const SizedBox(width: 10),
        Expanded(
          child: Text(mensagem, style: const TextStyle(color: Colors.white)),
        ),
      ],
    ),
  );
}
