import 'package:flutter/material.dart';
import 'package:gestao_manicure/controllers/auth_controller.dart';
import 'package:gestao_manicure/controllers/procedimento_controller.dart';
import 'package:gestao_manicure/models/procedimento_model.dart';
import 'package:gestao_manicure/views/novo_procedimento_page.dart';
import 'package:gestao_manicure/widgets/cabecalho.dart';
import 'package:gestao_manicure/widgets/mensagem_estado_tela.dart';

class ProcedimentosPage extends StatefulWidget {
  const ProcedimentosPage({super.key});

  @override
  State<ProcedimentosPage> createState() => _ProcedimentosPageState();
}

class _ProcedimentosPageState extends State<ProcedimentosPage> {
  final Color corMelancia = Color.fromARGB(255, 252, 108, 133);
  final Color corRoxo = Color.fromARGB(255, 155, 123, 234);
  final Color corRosaClaro = Color.fromARGB(255, 240, 227, 233);
  final Color corRosaGoiaba = Color.fromARGB(255, 220, 105, 137);

  final _campoDeBuscaController = TextEditingController();

  final ProcedimentoController _controller = ProcedimentoController();
  late Stream<List<ProcedimentoModel>> _procedimentosStream;

  void _buscarProcedimentos(String texto) {
    // Envia o texto para a controller da tela
  }

  @override
  void initState() {
    super.initState();
    final idUsuario = AuthController().usuarioAtual!.uid;
    _procedimentosStream = _controller.carregarProcedimentos(idUsuario);
  }

  @override
  void dispose() {
    _campoDeBuscaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                children: [
                  CabecalhoPagina(
                    rotulo: 'CATÁLOGO',
                    titulo: 'Meus Procedimentos',
                    dicaBotao: 'Adicionar procedimento',
                    onAdicionar: () => showDialog(
                      barrierDismissible: false,
                      context: context,
                      builder: (context) {
                        return Dialog(
                          backgroundColor: Colors.white,
                          insetPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 24,
                          ),

                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight:
                                  MediaQuery.of(context).size.height * 0.9,
                            ),
                            child: const NovoProcedimentoPage(),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  _constroiCampoDeBusca(),
                  const SizedBox(height: 14),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _constroiListaDeProcedimentos(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _constroiCampoDeBusca() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: corRosaClaro.withValues(alpha: 0.18),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _campoDeBuscaController,
        onChanged: _buscarProcedimentos,
        decoration: InputDecoration(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          hintText: 'Buscar procedimento...',
          hintStyle: const TextStyle(fontSize: 14),
          prefixIcon: const Icon(Icons.search_outlined, size: 20),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
            borderSide: BorderSide(color: corRosaClaro),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
            borderSide: BorderSide(color: corRosaGoiaba),
          ),
          fillColor: Colors.white,
          filled: true,
        ),
      ),
    );
  }

  Widget _constroiListaDeProcedimentos() {
    return StreamBuilder<List<ProcedimentoModel>>(
      stream: _procedimentosStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const MensagemEstadoTela(
            mensagem: 'Erro ao carregar procedimentos.',
            tipo: TipoMensagemEstadoTela.erro,
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator(color: corMelancia));
        }
        final procedimentos = snapshot.data ?? <ProcedimentoModel>[];
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Procedimentos cadastrados',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '${procedimentos.length.toString()} ${procedimentos.length == 1 ? 'item' : 'itens'}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
            Expanded(
              child: procedimentos.isEmpty
                  ? const MensagemEstadoTela(
                      mensagem: 'Nenhum procedimento cadastrado.',
                    )
                  : ListView.builder(
                      itemCount: procedimentos.length,
                      itemBuilder: (context, index) =>
                          CardProcedimento(procedimento: procedimentos[index]),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class CardProcedimento extends StatelessWidget {
  const CardProcedimento({super.key, required this.procedimento});

  final Color corRosaClaro = const Color.fromARGB(255, 240, 227, 233);
  final Color corRosaGoiaba = const Color.fromARGB(255, 220, 105, 137);
  final Color corRosaFramboesa = const Color.fromARGB(255, 190, 75, 105);
  final Color corLilas = const Color.fromARGB(255, 155, 123, 234);
  final ProcedimentoModel procedimento;

  String formataDuracaoEstimada(int duracaoEstimada) {
    int horas = duracaoEstimada ~/ 60;
    int min = duracaoEstimada - horas * 60;
    return horas > 0 && min > 0
        ? '${horas}h $min min'
        : horas <= 0
        ? '$min min'
        : '${horas}h';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: Padding(
        padding: const EdgeInsets.fromLTRB(15, 16, 12, 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              procedimento.descricao,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 1,
              width: double.infinity,
              child: CustomPaint(
                painter: _DivisorPontilhadoPainter(corRosaClaro),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  'R\$ ${procedimento.preco.toStringAsFixed(2).replaceAll('.', ',')}',
                  style: TextStyle(
                    color: corRosaGoiaba,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3EEFF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    spacing: 2,
                    children: [
                      Icon(Icons.timer_sharp, color: corLilas, size: 22),
                      Text(
                        formataDuracaoEstimada(procedimento.duracaoEstimada),
                        style: TextStyle(color: corLilas, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                _botaoAcao(Icons.edit, corLilas, 'Editar'),
                const SizedBox(width: 10),
                _botaoAcao(
                  Icons.delete_outline,
                  const Color(0xFFD83C58),
                  'Excluir',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _botaoAcao(IconData icone, Color cor, String dica) {
    return SizedBox(
      width: 36,
      height: 36,
      child: IconButton(
        tooltip: dica,
        onPressed: () {},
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

class _DivisorPontilhadoPainter extends CustomPainter {
  const _DivisorPontilhadoPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const dashWidth = 4.0;
    const dashGap = 3.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;

    for (double x = 0; x < size.width; x += dashWidth + dashGap) {
      final endX = (x + dashWidth).clamp(0.0, size.width);
      canvas.drawLine(
        Offset(x, size.height / 2),
        Offset(endX, size.height / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DivisorPontilhadoPainter oldDelegate) =>
      oldDelegate.color != color;
}
