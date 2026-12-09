import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/localizacao_service.dart';
import '../utils/resumir_endereco.dart';
import 'snackbar_mensagem.dart';

class MapaAtendimento extends StatefulWidget {
  final double latitude;
  final double longitude;
  final String endereco;

  const MapaAtendimento({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.endereco,
  });

  @override
  State<MapaAtendimento> createState() => _MapaAtendimentoState();
}

class _MapaAtendimentoState extends State<MapaAtendimento> {
  final _localizacaoService = LocalizacaoService();
  GoogleMapController? _mapaController;
  LatLng? _origem;
  bool _buscandoLocalizacao = false;
  String? _erroLocalizacao;
  bool _satelite = false;

  LatLng get _destino => LatLng(widget.latitude, widget.longitude);

  Future<void> _alternarMinhaLocalizacao() async {
    if (_buscandoLocalizacao) return;
    // O mesmo botão desliga a linha e volta ao destino quando a origem já está visível.
    if (_origem != null) {
      setState(() {
        _origem = null;
        _erroLocalizacao = null;
      });
      await _mapaController?.animateCamera(
        CameraUpdate.newLatLngZoom(_destino, 17),
      );
      return;
    }
    setState(() {
      _buscandoLocalizacao = true;
      _erroLocalizacao = null;
    });

    try {
      final posicao = await _localizacaoService.obterAtual();
      if (!mounted) return;
      setState(() => _origem = LatLng(posicao.latitude, posicao.longitude));
      await _enquadrarPontos();
    } on StateError catch (erro) {
      if (mounted) setState(() => _erroLocalizacao = erro.message);
    } on TimeoutException {
      if (mounted) {
        setState(() {
          _erroLocalizacao =
              'Não foi possível obter o GPS a tempo. Tente novamente.';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _erroLocalizacao =
              'Não foi possível mostrar sua localização. Tente novamente.';
        });
      }
    } finally {
      if (mounted) setState(() => _buscandoLocalizacao = false);
    }
  }

  Future<void> _enquadrarPontos() async {
    final origem = _origem;
    final controller = _mapaController;
    if (origem == null || controller == null) return;

    if (origem == _destino) {
      await controller.animateCamera(CameraUpdate.newLatLngZoom(_destino, 17));
      return;
    }
    // Os menores e maiores valores formam os limites que enquadram os dois pontos.
    await controller.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(
            math.min(origem.latitude, widget.latitude),
            math.min(origem.longitude, widget.longitude),
          ),
          northeast: LatLng(
            math.max(origem.latitude, widget.latitude),
            math.max(origem.longitude, widget.longitude),
          ),
        ),
        40,
      ),
    );
  }

  @override
  void dispose() {
    _mapaController?.dispose();
    super.dispose();
  }

  Widget _controleMapa({
    required String tooltip,
    required Widget icone,
    required VoidCallback? onPressed,
  }) {
    return Material(
      color: Colors.white.withValues(alpha: 0.8),
      elevation: 1,
      borderRadius: BorderRadius.circular(2),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        style: IconButton.styleFrom(
          foregroundColor: const Color(0xFF666666),
          minimumSize: const Size(36, 36),
          maximumSize: const Size(36, 36),
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
        ),
        icon: icone,
      ),
    );
  }

  Future<void> abrirGoogleMaps(BuildContext context) async {
    final url = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': '${widget.latitude},${widget.longitude}',
      'travelmode': 'driving',
    });

    try {
      final abriu = await launchUrl(url, mode: LaunchMode.externalApplication);

      if (!abriu) {
        throw Exception('Não foi possível abrir o Google Maps.');
      }
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        snackBarErro('Não foi possível abrir o Google Maps.'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final origem = _origem;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F9),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFFFAF7F9),
        surfaceTintColor: Colors.transparent,
        titleSpacing: 20,
        title: const Text(
          'Localização',
          style: TextStyle(
            color: Color(0xFF392B36),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              tooltip: 'Fechar mapa',
              onPressed: () => Navigator.of(context).pop(),
              style: IconButton.styleFrom(
                foregroundColor: const Color(0xFF8D7882),
              ),
              icon: const Icon(Icons.close, size: 20),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: FilledButton.icon(
            onPressed: () => abrirGoogleMaps(context),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF9B7BEA),
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              textStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            icon: const Icon(Icons.directions_outlined, size: 22),
            label: const Text('Ir com Google Maps'),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _cabecalhoEndereco(),
            if (_erroLocalizacao != null || origem != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  _erroLocalizacao ?? 'Linha direta até o atendimento. Não indica o caminho pelas ruas.',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF66545E),
                  ),
                ),
              ),
            Expanded(child: _construirMapa()),
          ],
        ),
      ),
    );
  }

  Widget _cabecalhoEndereco() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.location_on_outlined,
            color: Color(0xFFDF6B8B),
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              resumirEndereco(widget.endereco),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF66545E),
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirMapa() {
    final destino = _destino;
    final origem = _origem;
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        fit: StackFit.expand,
        children: [
          GoogleMap(
            zoomControlsEnabled: false,
            mapType: _satelite ? MapType.hybrid : MapType.normal,
            onMapCreated: (controller) {
              _mapaController = controller;
            },
            initialCameraPosition: CameraPosition(target: destino, zoom: 17),
            markers: {
              if (origem != null)
                Marker(
                  markerId: const MarkerId('origem'),
                  position: origem,
                  icon: BitmapDescriptor.defaultMarkerWithHue(
                    BitmapDescriptor.hueAzure,
                  ),
                  infoWindow: const InfoWindow(title: 'Sua localização'),
                ),
              Marker(
                markerId: const MarkerId('destino'),
                position: destino,
                icon: BitmapDescriptor.defaultMarkerWithHue(
                  BitmapDescriptor.hueRose,
                ),
                infoWindow: InfoWindow(title: resumirEndereco(widget.endereco)),
              ),
            },
            polylines: {
              // São só dois pontos ligados: esta linha não é uma rota pelas ruas.
              if (origem != null)
                Polyline(
                  polylineId: const PolylineId('linha_direta'),
                  points: [origem, destino],
                  color: const Color(0xFF9B7BEA),
                  width: 4,
                  geodesic: true,
                  patterns: [PatternItem.dash(12), PatternItem.gap(8)],
                ),
            },
          ),
          Positioned(
            top: 8,
            right: 8,
            child: IconButton(
              tooltip: _satelite ? 'Mostrar mapa normal' : 'Mostrar satélite',
              onPressed: () => setState(() => _satelite = !_satelite),
              style: IconButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: 0.65),
                foregroundColor: const Color(0xFF66545E),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              icon: Icon(
                _satelite ? Icons.map_outlined : Icons.layers_outlined,
                size: 20,
              ),
            ),
          ),
          _controlesMapa(),
        ],
      ),
    );
  }

  Widget _controlesMapa() {
    final origem = _origem;
    return Positioned(
      right: 8,
      bottom: 24,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _controleMapa(
            tooltip: origem == null
                ? 'Mostrar minha localização'
                : 'Ocultar minha localização e linha',
            onPressed: _buscandoLocalizacao ? null : _alternarMinhaLocalizacao,
            icone: _buscandoLocalizacao
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF8D7882),
                    ),
                  )
                : Icon(
                    Icons.my_location,
                    size: 18,
                    color: origem != null ? const Color(0xFF7854BC) : null,
                  ),
          ),
          const SizedBox(height: 8),
          _controleMapa(
            tooltip: 'Aproximar',
            icone: const Icon(Icons.add, size: 20),
            onPressed: () =>
                _mapaController?.animateCamera(CameraUpdate.zoomIn()),
          ),
          const SizedBox(height: 1),
          _controleMapa(
            tooltip: 'Afastar',
            icone: const Icon(Icons.remove, size: 20),
            onPressed: () =>
                _mapaController?.animateCamera(CameraUpdate.zoomOut()),
          ),
        ],
      ),
    );
  }
}
