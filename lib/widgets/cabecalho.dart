import 'package:flutter/material.dart';

/// Cabeçalho padrão das telas principais (Agenda, Procedimentos e Despesas).
/// Mostra um rótulo pequeno em destaque, o título da tela e um botão
/// circular de adicionar à direita.
class CabecalhoPagina extends StatelessWidget {
  const CabecalhoPagina({
    super.key,
    required this.rotulo,
    required this.titulo,
    required this.dicaBotao,
    required this.onAdicionar,
  });

  static const Color corMelancia = Color.fromARGB(255, 252, 108, 133);

  /// Texto pequeno acima do título (ex.: 'CATÁLOGO').
  final String rotulo;

  /// Título principal da tela (ex.: 'Meus Procedimentos').
  final String titulo;

  /// Texto do tooltip do botão de adicionar.
  final String dicaBotao;

  /// Ação executada ao tocar no botão de adicionar.
  final VoidCallback? onAdicionar;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                rotulo,
                style: const TextStyle(
                  fontSize: 12,
                  color: corMelancia,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Tooltip(
          message: dicaBotao,
          child: FilledButton(
            onPressed: onAdicionar,
            style: FilledButton.styleFrom(
              shape: const CircleBorder(),
              fixedSize: const Size(50, 50),
              backgroundColor: corMelancia,
              padding: EdgeInsets.zero,
            ),
            child: const Icon(Icons.add, color: Colors.white, size: 28),
          ),
        ),
      ],
    );
  }
}
