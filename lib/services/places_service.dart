import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';

class PlacesService {
  final FlutterGooglePlacesSdk _places;

  PlacesService({FlutterGooglePlacesSdk? places})
    : _places =
          places ??
          FlutterGooglePlacesSdk(
            const String.fromEnvironment('GOOGLE_API_KEY'),
            locale: const Locale('pt', 'BR'),
            useNewApi: true,
          );

  // As buscas da mesma escolha de endereço devem continuar a sessão em andamento.
  bool _novaSessao = true;

  Future<List<AutocompletePrediction>> buscarSugestoes(String texto) async {
    if (_places.apiKey.isEmpty) {
      throw StateError('Execute o app com --dart-define-from-file=env.json');
    }

    final novaSessao = _novaSessao;
    // Reserva a sessão antes de aguardar, inclusive com buscas sobrepostas.
    _novaSessao = false;
    final resposta = await _places.findAutocompletePredictions(
      texto,
      countries: ['BR'],
      newSessionToken: novaSessao,
    );
    return resposta.predictions;
  }

  Future<GeoPoint> buscarLocalizacao(String placeId) async {
    try {
      final resposta = await _places.fetchPlace(
        placeId,
        // Pedir só as coordenadas evita solicitar dados de que o formulário não precisa.
        fields: [PlaceField.Location],
      );
      final coordenadas = resposta.place?.latLng;
      if (coordenadas == null) {
        throw StateError('O lugar selecionado não possui coordenadas.');
      }
      return GeoPoint(coordenadas.lat, coordenadas.lng);
    } finally {
      // Depois da tentativa de seleção, a próxima busca começa outra sessão.
      _novaSessao = true;
    }
  }
}
