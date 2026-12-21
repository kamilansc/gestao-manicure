import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/localizacao_service.dart';
import '../utils/resumir_endereco.dart';
import 'snackbar_mensagem.dart';
import '../models/rota_model.dart';
import '../services/rota_service.dart';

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
  final _rotaService = RotaService();

  RotaModel? _rota;
  bool _calculandoRota = false;
  LatLng get _destino => LatLng(widget.latitude, widget.longitude);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _alternarMinhaLocalizacao();
    });
  }

  Future<void> _alternarMinhaLocalizacao() async {
    if (_buscandoLocalizacao || _calculandoRota) return;
    // O mesmo botão oculta a localização e a rota e volta ao destino.
    if (_origem != null) {
      setState(() {
        _origem = null;
        _rota = null;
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
      if (!mounted) return;
      await _calcularRota();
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

  Future<void> _calcularRota() async {
    if (_calculandoRota || _rota != null) return;

    final origem = _origem;

    if (origem == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        snackBarErro('Mostre sua localização antes de calcular a rota.'),
      );
      return;
    }

    setState(() {
      _calculandoRota = true;
    });

    try {
      final rota = await _rotaService.calcularRota(
        origem: origem,
        destino: _destino,
      );

      // Descarta a resposta se o modal fechou ou a origem mudou durante a consulta.
      if (!mounted || _origem != origem) return;

      setState(() {
        _rota = rota;
      });
      await _enquadrarPontos();
    } on StateError catch (erro) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(snackBarErro(erro.message));
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        snackBarErro('Não foi possível calcular a rota. Tente novamente.'),
      );
    } finally {
      if (mounted) {
        setState(() {
          _calculandoRota = false;
        });
      }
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
    // Inclui as curvas do trajeto para que a câmera enquadre toda a rota.
    final pontos = [origem, _destino, ...?_rota?.pontos];
    final latitudes = pontos.map((ponto) => ponto.latitude);
    final longitudes = pontos.map((ponto) => ponto.longitude);
    await controller.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(
            latitudes.reduce(math.min),
            longitudes.reduce(math.min),
          ),
          northeast: LatLng(
            latitudes.reduce(math.max),
            longitudes.reduce(math.max),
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

      ScaffoldMessenger.of(context)
          .showSnackBar(snackBarErro('Não foi possível abrir o Google Maps.'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final rota = _rota;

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
            if (_erroLocalizacao != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  _erroLocalizacao!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF66545E),
                  ),
                ),
              ),
            if (_buscandoLocalizacao || _calculandoRota)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF9B7BEA),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _calculandoRota
                          ? 'Calculando trajeto...'
                          : 'Obtendo sua localização...',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF66545E),
                      ),
                    ),
                  ],
                ),
              ),
            if (rota != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '${(rota.distanciaMetros / 1000).toStringAsFixed(1).replaceAll('.', ',')} km'
                  ' • aproximadamente ${(rota.duracaoSegundos / 60).ceil()} min',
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
    final rota = _rota;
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
              if (_origem != null) _enquadrarPontos();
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
              if (rota != null)
                Polyline(
                  polylineId: const PolylineId('rota'),
                  points: rota.pontos,
                  color: const Color(0xFF9B7BEA),
                  width: 5,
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
            onPressed: _buscandoLocalizacao || _calculandoRota
                ? null
                : _alternarMinhaLocalizacao,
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
