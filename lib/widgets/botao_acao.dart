import 'package:flutter/material.dart';

class BotaoAcao extends StatelessWidget {
  const BotaoAcao({
    super.key,
    required this.icone,
    required this.cor,
    required this.dica,
    required this.onPressed,
  });

  final IconData icone;
  final Color cor;
  final String dica;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      height: 36,
      child: IconButton(
        tooltip: dica,
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        iconSize: 21,
        style: IconButton.styleFrom(
          foregroundColor: cor,
          backgroundColor: cor.withValues(alpha: 0.1),
          side: BorderSide(color: cor.withValues(alpha: 0.25)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
        ),
        icon: Icon(icone),
      ),
    );
  }
}
