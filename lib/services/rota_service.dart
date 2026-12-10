import 'package:flutter/foundation.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:google_api_headers/google_api_headers.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../models/rota_model.dart';

class RotaService {
  Future<RotaModel> calcularRota({
    required LatLng origem,
    required LatLng destino,
  }) async {
    const chave = String.fromEnvironment('GOOGLE_API_KEY');

    if (chave.isEmpty) {
      throw StateError('Confira a configuração de rotas no env.json.');
    }

    // Identifica o app instalado para usar a chave com restrição Android.
    final cabecalhos = await GoogleApiHeaders().getHeaders();
    if (cabecalhos.isEmpty) {
      throw StateError(
        'Não foi possível identificar o aplicativo para calcular a rota.',
      );
    }

    final resposta = await PolylinePoints(apiKey: chave)
        .getRouteBetweenCoordinatesV2(
          request: RoutesApiRequest(
            origin: PointLatLng(origem.latitude, origem.longitude),
            destination: PointLatLng(destino.latitude, destino.longitude),
            headers: cabecalhos,
          ),
          timeout: const Duration(seconds: 15),
        );

    if (resposta.errorMessage != null) {
      if (kDebugMode) {
        debugPrint(
          'Routes API: ${resposta.errorMessage!.replaceAll(chave, '[CHAVE OCULTA]')}',
        );
      }
      throw StateError('Não foi possível calcular a rota. Tente novamente.');
    }

    final rota = resposta.primaryRoute;
    if (rota == null) {
      throw StateError('Nenhuma rota encontrada para esse endereço.');
    }

    final pontos = rota.polylinePoints;
    final duracao = rota.duration;
    if (pontos == null || pontos.isEmpty || duracao == null) {
      if (kDebugMode) {
        debugPrint(
          'Routes API: resposta incompleta (pontos: ${pontos?.length}, duração: $duracao).',
        );
      }
      throw StateError('Não foi possível calcular a rota. Tente novamente.');
    }

    // O mapa usa LatLng; o pacote de rotas devolve pontos em outro formato.
    return RotaModel(
      pontos: pontos
          .map((ponto) => LatLng(ponto.latitude, ponto.longitude))
          .toList(),
      distanciaMetros: rota.distanceMeters ?? 0,
      duracaoSegundos: duracao.toDouble(),
    );
  }
}
