import 'package:google_maps_flutter/google_maps_flutter.dart';

class RotaModel {
  final List<LatLng> pontos;
  final int distanciaMetros;
  final double duracaoSegundos;

  RotaModel({
    required this.pontos,
    required this.distanciaMetros,
    required this.duracaoSegundos,
  });
}
