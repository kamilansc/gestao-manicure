import '../utils/formatadores.dart';

import 'package:flutter/material.dart';

import '../controllers/atendimento_controller.dart';
import '../controllers/auth_controller.dart';
import '../models/atendimento_model.dart';
import '../models/procedimento_model.dart';
import '../widgets/snackbar_mensagem.dart';

/// Estado de tela de um procedimento: o campo de valor e a caixa marcada.
class _LinhaProcedimento {
  final String idProcedimento;
  final String descricao;
  final TextEditingController valorController;
  bool realizado = true;
  String? erroValor;

  _LinhaProcedimento({
    required this.idProcedimento,
    required this.descricao,
    required String valor,
  }) : valorController = TextEditingController(text: valor);

  ItemConfirmacao get item => (
    idProcedimento: idProcedimento,
    descricao: descricao,
    valor: valorController.text,
    realizado: realizado,
  );
}

class ConfirmacaoAtendimentoPage extends StatefulWidget {
  final AtendimentoModel atendimento;

  const ConfirmacaoAtendimentoPage({super.key, required this.atendimento});

  @override
  State<ConfirmacaoAtendimentoPage> createState() =>
      _ConfirmacaoAtendimentoPageState();
}

class _ConfirmacaoAtendimentoPageState
    extends State<ConfirmacaoAtendimentoPage> {
  final Color corRoxo = const Color(0xFF9575CD);
  final Color corTexto = const Color(0xFF392B36);
  final Color corRosa = const Color(0xFFDF6B8B);
  final Color corBordaFoco = const Color.fromARGB(255, 252, 108, 133);
  final Color corFundoItem = const Color(0xFFFFF5F7);
  final Color corBordaItem = const Color(0xFFF0E5E8);

  final AtendimentoController _controller = AtendimentoController();
  final AuthController _authController = AuthController();

  late final List<_LinhaProcedimento> _linhas;
  bool _salvando = false;
  String? _erroSelecao;
  String? _erroGeral;

  @override
  void initState() {
    super.initState();
    _linhas = widget.atendimento.procedimentos
        .map(
          (procedimento) => _LinhaProcedimento(
            idProcedimento: procedimento.idProcedimento,
            descricao: procedimento.descricao,
            valor: _controller.formatarValorCampo(procedimento.valorAplicado),
          ),
        )
        .toList();
  }

  @override
  void dispose() {
    for (final linha in _linhas) {
      linha.valorController.dispose();
    }
    super.dispose();
  }

  List<ItemConfirmacao> get _itens =>
      _linhas.map((linha) => linha.item).toList();

  void _tirarFoco() => FocusManager.instance.primaryFocus?.unfocus();

  Future<void> _adicionarProcedimentoExtra() async {
    _tirarFoco();

    final procedimento = await showModalBottomSheet<ProcedimentoModel>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _seletorProcedimento(),
    );

    if (procedimento == null || !mounted) return;

    setState(() {
      _erroSelecao = null;
      _linhas.add(
        _LinhaProcedimento(
          idProcedimento: procedimento.id!,
          descricao: procedimento.descricao,
          valor: _controller.formatarValorCampo(procedimento.preco),
        ),
      );
    });
  }

  Future<void> _finalizarAtendimento() async {
    if (_salvando) return;
    _tirarFoco();

    if (!_validar()) return;

    setState(() {
      _salvando = true;
      _erroGeral = null;
    });

    try {
      await _controller.confirmarAtendimento(
        idAtendimento: widget.atendimento.id!,
        itens: _itens,
      );
    } catch (erro) {
      if (!mounted) return;

      setState(() {
        _salvando = false;
        _erroGeral = erro is ArgumentError
            ? erro.message.toString()
            : 'Não foi possível finalizar o atendimento. Tente novamente.';
      });
      return;
    }

    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);

    Navigator.pop(context);

    messenger.showSnackBar(
      snackBarSucesso('Atendimento concluído com sucesso!'),
    );
  }

  /// Mostra os erros na própria página, como na tela de nova despesa.
  /// Só os procedimentos marcados têm o valor validado.
  bool _validar() {
    setState(() {
      _erroSelecao = _controller.validarSelecao(_itens);
      for (final linha in _linhas) {
        linha.erroValor = linha.realizado
            ? _controller.validarValor(linha.valorController.text)
            : null;
      }
    });

    return _erroSelecao == null &&
        _linhas.every((linha) => linha.erroValor == null);
  }

  Widget _textoErro(String mensagem) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, top: 4),
      child: Text(
        mensagem,
        style: TextStyle(
          color: Theme.of(context).colorScheme.error,
          fontSize: 12,
        ),
      ),
    );
  }

  // ---------- Widgets ----------

  Widget _cabecalho() {
    final atendimento = widget.atendimento;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'CONCLUIR ATENDIMENTO',
              style: TextStyle(
                color: corRoxo,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
              ),
            ),
            IconButton(
              onPressed: () => Navigator.pop(context),
              tooltip: 'Fechar',
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        Text(
          '${atendimento.nomeCliente} '
          '(${formatarHora(atendimento.data)})',
          style: TextStyle(
            color: corTexto,
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Divider(color: Colors.grey.shade400),
      ],
    );
  }

  InputDecoration _decoracaoValor({required bool comErro}) {
    OutlineInputBorder borda(Color cor, [double largura = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: cor, width: largura),
        );

    return InputDecoration(
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      prefixIcon: const Padding(
        padding: EdgeInsets.only(left: 8, right: 4),
        child: Text(
          'R\$',
          style: TextStyle(fontSize: 12, color: Color(0xFF8D7882)),
        ),
      ),
      prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      filled: true,
      fillColor: Colors.white,
      border: borda(Colors.grey.shade300),
      enabledBorder: borda(Colors.grey.shade300),
      focusedBorder: borda(corBordaFoco, 2),
      // Só a borda vermelha: a mensagem aparece embaixo da linha inteira,
      // porque o campo é estreito demais para ela.
      error: comErro ? const SizedBox.shrink() : null,
      errorBorder: borda(Theme.of(context).colorScheme.error),
      focusedErrorBorder: borda(Theme.of(context).colorScheme.error, 2),
    );
  }

  Widget _linhaProcedimento(_LinhaProcedimento linha) {
    return Padding(
      key: ObjectKey(linha),
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _caixaProcedimento(linha),
          if (linha.erroValor != null) _textoErro(linha.erroValor!),
        ],
      ),
    );
  }

  Widget _caixaProcedimento(_LinhaProcedimento linha) {
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 6, 12, 6),
      decoration: BoxDecoration(
        color: linha.realizado ? const Color(0xFFF7F6F7) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: corBordaItem),
      ),
      child: Row(
        children: [
          Checkbox(
            value: linha.realizado,
            activeColor: corRosa,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
            onChanged: _salvando
                ? null
                : (marcado) => setState(() {
                    linha.realizado = marcado!;
                    _erroSelecao = null;
                    if (!linha.realizado) linha.erroValor = null;
                  }),
          ),
          Expanded(
            child: Text(
              linha.descricao,
              style: TextStyle(
                color: linha.realizado ? corTexto : Colors.grey.shade500,
                fontWeight: FontWeight.w500,
                fontSize: 15,
                decoration: linha.realizado
                    ? TextDecoration.none
                    : TextDecoration.lineThrough,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 92,
            child: TextField(
              controller: linha.valorController,
              enabled: !_salvando,
              textAlign: TextAlign.right,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: TextStyle(fontWeight: FontWeight.bold, color: corTexto),
              decoration: _decoracaoValor(comErro: linha.erroValor != null),
              onChanged: (_) => setState(() => linha.erroValor = null),
              onTapOutside: (_) => _tirarFoco(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _listaProcedimentos() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Marque os procedimentos que foram feitos, ajuste valores se '
          'necessário ou adicione extras:',
          style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
        ),
        const SizedBox(height: 16),
        if (_linhas.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              'Nenhum procedimento na lista.',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
        ..._linhas.map(_linhaProcedimento),
        if (_erroSelecao != null) _textoErro(_erroSelecao!),
      ],
    );
  }

  Widget _botaoAdicionarExtra() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: _salvando ? null : _adicionarProcedimentoExtra,
        style: OutlinedButton.styleFrom(
          backgroundColor: corRoxo.withValues(alpha: 0.08),
          foregroundColor: corRoxo,
          side: BorderSide(color: corRoxo.withValues(alpha: 0.6)),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text(
          '+ Adicionar Procedimento Extra',
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  Widget _totalAReceber() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: corFundoItem,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: corBordaItem),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Total a receber:',
            style: TextStyle(
              color: corTexto,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
          Text(
            formatarMoeda(_controller.calcularTotal(_itens)),
            style: TextStyle(
              color: corRosa,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
        ],
      ),
    );
  }

  Widget _botoesAcao() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              backgroundColor: const Color(0xFFECEAEC),
              foregroundColor: const Color(0xFF777177),
              side: BorderSide.none,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Cancelar'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: ElevatedButton(
            onPressed: _salvando ? null : _finalizarAtendimento,
            style: ElevatedButton.styleFrom(
              backgroundColor: corRosa,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _salvando
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Finalizar',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(width: 6),
                      Icon(Icons.check, size: 18),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _seletorProcedimento() {
    final idsNoAtendimento = _linhas
        .map((linha) => linha.idProcedimento)
        .toSet();

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.6,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Procedimento extra',
            style: TextStyle(
              color: corTexto,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Divider(color: Color(0xFFE9DDE1)),
          Flexible(
            child: StreamBuilder<List<ProcedimentoModel>>(
              stream: _controller.carregarProcedimentosDisponiveis(
                idUsuario: _authController.usuarioAtual!.uid,
                idsNoAtendimento: idsNoAtendimento,
              ),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Erro ao carregar procedimentos.'),
                  );
                }

                if (!snapshot.hasData) {
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: CircularProgressIndicator(color: corBordaFoco),
                    ),
                  );
                }

                final disponiveis = snapshot.data!;

                if (disponiveis.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Nenhum outro procedimento disponível.'),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  itemCount: disponiveis.length,
                  itemBuilder: (context, index) {
                    final procedimento = disponiveis[index];

                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        procedimento.descricao,
                        style: TextStyle(
                          color: corTexto,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      subtitle: Text('${procedimento.duracaoEstimada} min'),
                      trailing: Text(
                        formatarMoeda(procedimento.preco),
                        style: const TextStyle(
                          color: Color(0xFFB94D68),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onTap: () => Navigator.pop(context, procedimento),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _cabecalho(),
              const SizedBox(height: 12),
              _listaProcedimentos(),
              const SizedBox(height: 10),
              _botaoAdicionarExtra(),
              const SizedBox(height: 16),
              _totalAReceber(),
              if (_erroGeral != null) _textoErro(_erroGeral!),
              const SizedBox(height: 20),
              _botoesAcao(),
            ],
          ),
        ),
      ),
    );
  }
}
