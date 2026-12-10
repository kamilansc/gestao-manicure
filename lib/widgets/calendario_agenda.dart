import 'package:flutter/material.dart';
import 'package:gestao_manicure/widgets/divisor_pontilhado.dart';

class CalendarioAgenda extends StatefulWidget {
  final DateTime dataSelecionada;
  final ValueChanged<DateTime> onDataSelecionada;
  final Set<DateTime> diasComAtendimento;
  final VoidCallback onVoltarParaHoje;

  const CalendarioAgenda({
    super.key,
    required this.dataSelecionada,
    required this.onDataSelecionada,
    required this.diasComAtendimento,
    required this.onVoltarParaHoje,
  });

  @override
  State<CalendarioAgenda> createState() => _CalendarioAgendaState();
}

class _CalendarioAgendaState extends State<CalendarioAgenda> {
  late DateTime _mesExibido;

  @override
  void initState() {
    super.initState();
    _mesExibido = widget.dataSelecionada;
  }

  String _nomeMes(int mes) {
    const meses = [
      'Janeiro',
      'Fevereiro',
      'Março',
      'Abril',
      'Maio',
      'Junho',
      'Julho',
      'Agosto',
      'Setembro',
      'Outubro',
      'Novembro',
      'Dezembro',
    ];

    return meses[mes - 1];
  }

  List<Widget> _gerarDiasDoMes() {
    final primeiroDia = DateTime(
      _mesExibido.year,
      _mesExibido.month,
      1,
    );

    final quantidadeDias = DateTime(
      _mesExibido.year,
      _mesExibido.month + 1,
      0,
    ).day;

    // Domingo passa a ser a primeira coluna.
    final deslocamento = primeiroDia.weekday % 7;

    final totalCelulas =
        ((deslocamento + quantidadeDias + 6) ~/ 7) * 7;

    return List.generate(totalCelulas, (index) {
      final data = primeiroDia
          .subtract(Duration(days: deslocamento))
          .add(Duration(days: index));

      final pertenceAoMes = data.month == _mesExibido.month;

      final selecionado =
          data.year == widget.dataSelecionada.year &&
          data.month == widget.dataSelecionada.month &&
          data.day == widget.dataSelecionada.day;

      final temAtendimento = widget.diasComAtendimento.any(
        (dia) =>
            dia.year == data.year &&
            dia.month == data.month &&
            dia.day == data.day,
      );

      final hoje = data.year == DateTime.now().year &&
          data.month == DateTime.now().month &&
          data.day == DateTime.now().day;

      return Center(
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () {
            widget.onDataSelecionada(data);
          },
          child: Container(
            width: 35,
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: selecionado
                  ? const Color(0xFFDF6B8B)
                  : Colors.transparent,
              border: hoje && !selecionado
                  ? Border.all(
                      color: const Color(0xFFDF6B8B),
                      width: 1.2,
                    )
                  : null,
            ),
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${data.day}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight:
                        selecionado ? FontWeight.bold : FontWeight.normal,
                    color: selecionado
                        ? Colors.white
                        : pertenceAoMes
                            ? const Color(0xFF392B36)
                            : const Color(0xFFD3C9CE),
                  ),
                ),

                const SizedBox(height: 3),

                if (temAtendimento)
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selecionado
                          ? Colors.white
                          : const Color(0xFFDF6B8B),
                    ),
                  )
                else
                  const SizedBox(width: 5, height: 5),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _itemLegenda({
    required Color cor,
    required String rotulo,
    bool preenchido = false,
    bool bolinha = false,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: bolinha ? 7 : 13,
          height: bolinha ? 7 : 13,
          decoration: BoxDecoration(
            color: (preenchido || bolinha)
              ? cor
              : Colors.transparent,
            shape: bolinha ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: bolinha
                ? null
                : BorderRadius.circular(3),
            border: bolinha || preenchido
                ? null
                : Border.all(color: cor, width: 1.3),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          rotulo,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF8D7882),
          ),
        ),
      ],
    );
  }

  Widget _calendarioCompacto() {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'SUA AGENDA',
                          style: TextStyle(
                            color: Color(0xFF9575CD),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const Text(
                          'Calendário',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF392B36),
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      tooltip: 'Fechar',
                      icon: const Icon(Icons.close),
                      color: Color(0xFF8D7882),
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Container(
                  height: 0.5,
                  color: Colors.grey.shade400,
                ),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _mesExibido = DateTime(
                            _mesExibido.year,
                            _mesExibido.month - 1,
                          );
                        });
                      },
                      icon: const Icon(
                        Icons.chevron_left,
                        color: Color(0xFFDF6B8B),
                        size: 28,
                      ),
                    ),

                    Text(
                      '${_nomeMes(_mesExibido.month)} / ${_mesExibido.year}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF392B36),
                      ),
                    ),

                    IconButton(
                      onPressed: () {
                        setState(() {
                          _mesExibido = DateTime(
                            _mesExibido.year,
                            _mesExibido.month + 1,
                          );
                        });
                      },
                      icon: const Icon(
                        Icons.chevron_right,
                        color: Color(0xFFDF6B8B),
                        size: 28,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Row(
                  children: const [
                  'DOM',
                  'SEG',
                  'TER',
                  'QUA',
                  'QUI',
                  'SEX',
                  'SÁB',
                  ].map((dia) {
                    return Expanded(
                      child: Center(
                        child: Text(
                          dia,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF8D7882),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 12),

                GridView.count(
                  crossAxisCount: 7,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 4,
                  childAspectRatio: 1.2,
                  children: _gerarDiasDoMes(),
                ),

                const SizedBox(height: 12),

                const DivisorPontilhado(
                  color: Color(0xFFE9E2E5),
                ),

                const SizedBox(height: 16),

                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 16,
                  runSpacing: 10,
                  children: [
                    _itemLegenda(
                      cor: const Color(0xFFDF6B8B),
                      rotulo: 'Selecionado',
                      preenchido: true,
                    ),
                    _itemLegenda(
                      cor: const Color(0xFFDF6B8B),
                      rotulo: 'Hoje',
                      preenchido: false,
                    ),
                    _itemLegenda(
                      cor: const Color(0xFFDF6B8B),
                      rotulo: 'Com cliente',
                      bolinha: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return _calendarioCompacto();
  }
}
