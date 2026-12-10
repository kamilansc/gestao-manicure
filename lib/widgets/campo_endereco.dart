import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';

import '../services/places_service.dart';
import '../utils/resumir_endereco.dart';

class CampoEndereco extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<GeoPoint?> onLocalizacaoAlterada;
  final String? errorText;
  final PlacesService? service;

  const CampoEndereco({
    super.key,
    required this.controller,
    required this.onLocalizacaoAlterada,
    this.errorText,
    this.service,
  });

  @override
  State<CampoEndereco> createState() => _CampoEnderecoState();
}

class _CampoEnderecoState extends State<CampoEndereco> {
  static const _rosa = Color(0xFFDF6B8B);
  static const _texto = Color(0xFF392B36);
  static const _textoSecundario = Color(0xFF8D7882);

  late final PlacesService _service = widget.service ?? PlacesService();
  Timer? _espera;
  List<AutocompletePrediction> _sugestoes = [];
  String? _erro;
  int _versaoBusca = 0;
  bool _buscando = false;
  bool _selecionando = false;

  @override
  void dispose() {
    _espera?.cancel();
    super.dispose();
  }

  void _buscar(String texto) {
    _espera?.cancel();
    final versao = ++_versaoBusca;
    final busca = texto.trim();
    // Editar o texto invalida as coordenadas do endereço selecionado anteriormente.
    widget.onLocalizacaoAlterada(null);

    setState(() {
      _sugestoes = [];
      _erro = null;
      _buscando = false;
    });
    if (busca.length < 3) return;

    // Cada nova tecla reinicia a espera para não consultar a API a cada caractere.
    _espera = Timer(const Duration(milliseconds: 700), () async {
      if (!mounted) return;
      setState(() => _buscando = true);
      try {
        final sugestoes = await _service.buscarSugestoes(busca);
        // A tela pode ter fechado ou uma busca mais recente já pode ter começado.
        if (!mounted || versao != _versaoBusca) return;
        setState(() {
          _sugestoes = sugestoes;
          _erro = sugestoes.isEmpty ? 'Nenhum endereço encontrado.' : null;
        });
      } catch (_) {
        if (!mounted || versao != _versaoBusca) return;
        setState(() {
          _erro =
              'Não foi possível buscar endereços. Tente novamente mais tarde.';
        });
      } finally {
        if (mounted && versao == _versaoBusca) {
          setState(() => _buscando = false);
        }
      }
    });
  }

  Future<void> _selecionar(AutocompletePrediction sugestao) async {
    if (_selecionando) return;
    _espera?.cancel();
    ++_versaoBusca;
    setState(() {
      _selecionando = true;
      _buscando = false;
      _erro = null;
    });

    try {
      final localizacao = await _service.buscarLocalizacao(sugestao.placeId);
      if (!mounted) return;
      // Alterar o controller por código não chama onChanged nem inicia outra busca.
      widget.controller.text = sugestao.fullText;
      setState(() => _sugestoes = []);
      widget.onLocalizacaoAlterada(localizacao);
      if (mounted) FocusScope.of(context).unfocus();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _erro = 'Não foi possível selecionar o endereço. Tente novamente.';
      });
    } finally {
      if (mounted) setState(() => _selecionando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: widget.controller,
          onChanged: _buscar,
          readOnly: _selecionando,
          decoration: InputDecoration(
            hintText: 'Busque uma rua ou um lugar',
            hintStyle: const TextStyle(color: _textoSecundario, fontSize: 14),
            filled: true,
            fillColor: Colors.white,
            errorText: widget.errorText,
            errorStyle: const TextStyle(color: Colors.red, fontSize: 12),
            prefixIcon: const Icon(Icons.location_on_outlined, color: _rosa),
            suffixIcon: _buscando || _selecionando
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: _rosa,
                      ),
                    ),
                  )
                : null,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE9DDE1)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _rosa, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.red),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.red, width: 2),
            ),
          ),
        ),
        if (_erro != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              _erro!,
              style: const TextStyle(color: _textoSecundario, fontSize: 12),
            ),
          ),
        if (_sugestoes.isNotEmpty) _listaSugestoes(),
      ],
    );
  }

  Widget _listaSugestoes() {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Material(
        color: const Color(0xFFFFF5F7),
        elevation: 2,
        shadowColor: const Color(0x1F392B36),
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220),
              child: ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                itemCount: _sugestoes.length,
                separatorBuilder: (_, _) => const Divider(
                  height: 1,
                  indent: 52,
                  color: Color(0xFFF0E8EC),
                ),
                itemBuilder: (context, index) {
                  final sugestao = _sugestoes[index];
                  return _itemSugestao(sugestao);
                },
              ),
            ),
            const Divider(height: 1, color: Color(0xFFF0E8EC)),
            const Padding(
              padding: EdgeInsets.all(10),
              child: Image(
                image: FlutterGooglePlacesSdk.ASSET_POWERED_BY_GOOGLE_ON_WHITE,
                height: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _itemSugestao(AutocompletePrediction sugestao) {
    return ListTile(
      enabled: !_selecionando,
      onTap: () => _selecionar(sugestao),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFFFBE1E8),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(
          Icons.location_on_outlined,
          color: Color(0xFFB94D68),
          size: 20,
        ),
      ),
      title: Text(
        sugestao.primaryText,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: _texto,
        ),
      ),
      subtitle: Text(
        resumirEndereco(sugestao.secondaryText),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12, color: Color(0xFF66545E)),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        size: 18,
        color: _textoSecundario,
      ),
    );
  }
}
