import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_api_headers/google_api_headers.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:gestao_manicure/services/rota_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const origem = LatLng(38.5, -120.2);
  const destino = LatLng(43.252, -126.453);

  setUp(() async {
    GoogleApiHeaders.clear();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/package_info'),
      (_) async => {
        'appName': 'Teste',
        'packageName': 'teste.pacote',
        'version': '1.0.0',
        'buildNumber': '1',
      },
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('google_api_headers'),
      (call) async {
        expect(call.method, 'getSigningCertSha1');
        expect(call.arguments, 'teste.pacote');
        return 'AABB';
      },
    );
    // Simula o Android e preenche o cache do plugin no teste executado no Windows.
    await GoogleApiHeaders(_AndroidTeste()).getHeaders();
  });

  tearDown(GoogleApiHeaders.clear);

  test('converte a rota e mantém os cabeçalhos da chave Android', () async {
    final client = MockClient((request) async {
      expect(request.url.host, 'routes.googleapis.com');
      expect(request.headers['X-Android-Package'], 'teste.pacote');
      expect(request.headers['X-Android-Cert'], 'AABB');
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['routingPreference'], 'TRAFFIC_UNAWARE');
      expect(body['travelMode'], 'DRIVE');
      expect(body['origin']['location']['latLng']['latitude'], 38.5);
      return http.Response(
        jsonEncode({
          'routes': [
            {
              'distanceMeters': 1234,
              'duration': '120s',
              'polyline': {'encodedPolyline': '_p~iF~ps|U_ulLnnqC_mqNvxq`@'},
            },
          ],
        }),
        200,
      );
    });

    final rota = await http.runWithClient(
      () => RotaService().calcularRota(origem: origem, destino: destino),
      () => client,
    );

    expect(rota.pontos, [origem, const LatLng(40.7, -120.95), destino]);
    expect(rota.distanciaMetros, 1234);
    expect(rota.duracaoSegundos, 120);
  });

  test('informa quando não existe rota', () async {
    await expectLater(
      http.runWithClient(
        () => RotaService().calcularRota(origem: origem, destino: destino),
        () => MockClient((_) async => http.Response('{"routes":[]}', 200)),
      ),
      throwsA(
        isA<StateError>().having(
          (erro) => erro.message,
          'mensagem',
          'Nenhuma rota encontrada para esse endereço.',
        ),
      ),
    );
  });

  test('trata falha da API sem retornar uma rota vazia', () async {
    await expectLater(
      http.runWithClient(
        () => RotaService().calcularRota(origem: origem, destino: destino),
        () => MockClient(
          (_) async =>
              http.Response('{"error":{"message":"API desativada"}}', 403),
        ),
      ),
      throwsA(isA<StateError>()),
    );
  });

  test(
    'não consulta rotas quando não consegue identificar o aplicativo',
    () async {
      GoogleApiHeaders.clear();
      await expectLater(
        RotaService().calcularRota(origem: origem, destino: destino),
        throwsA(
          isA<StateError>().having(
            (erro) => erro.message,
            'mensagem',
            'Não foi possível identificar o aplicativo para calcular a rota.',
          ),
        ),
      );
    },
  );
}

class _AndroidTeste implements MyPlatform {
  @override
  bool get isAndroid => true;
  @override
  bool get isIos => false;
  @override
  bool get isDesktop => false;
}
