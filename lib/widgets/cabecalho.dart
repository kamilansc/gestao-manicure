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
    this.dicaBotaoSecundario,
    this.onBotaoSecundario,
    this.acaoVoltarParaHoje,
  });

  final VoidCallback? acaoVoltarParaHoje;

  static const Color corMelancia = Color.fromARGB(255, 252, 108, 133);

  /// Texto pequeno acima do título (ex.: 'CATÁLOGO').
  final String rotulo;

  /// Título principal da tela (ex.: 'Meus Procedimentos').
  final String titulo;

  /// Texto do tooltip do botão de adicionar.
  final String dicaBotao;

  /// Ação executada ao tocar no botão de adicionar.
  final VoidCallback? onAdicionar;
  final String? dicaBotaoSecundario;
  final VoidCallback? onBotaoSecundario;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  rotulo,
                  style: const TextStyle(
                    fontSize: 12,
                    color: corMelancia,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                if (acaoVoltarParaHoje != null) ...[
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: acaoVoltarParaHoje,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: corMelancia,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      side: const BorderSide(color: corMelancia),
                      shape: const StadiumBorder(),
                    ),
                    child: const Text(
                      '↶ Voltar para hoje',
                      style: TextStyle(fontSize: 10),
                    ),
                  ),
                ],
              ],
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
        if (onBotaoSecundario != null) ...[
          Tooltip(
            message: dicaBotaoSecundario ?? 'Calendário',
            child: OutlinedButton(
              onPressed: onBotaoSecundario,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                fixedSize: const Size(40, 40),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                backgroundColor: Colors.transparent,
                padding: EdgeInsets.zero,
                side: const BorderSide(color: corMelancia),
              ),
              child: const Icon(
                Icons.calendar_month,
                color: corMelancia,
                size: 21,
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
        Tooltip(
          message: dicaBotao,
          child: FilledButton(
            onPressed: onAdicionar,
            style:  FilledButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              fixedSize: const Size(40, 40),
              minimumSize: const Size(40, 40),
              maximumSize: const Size(40, 40),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              backgroundColor: corMelancia,
              padding: EdgeInsets.zero,
            ),
            child: const Icon(Icons.add, color: Colors.white, size: 21),
          ),
        ),
      ],
    );
  }
}
