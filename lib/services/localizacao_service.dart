import 'package:geolocator/geolocator.dart';

class LocalizacaoService {
  Future<Position> obterAtual() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw StateError('Ative a localização do celular e tente novamente.');
    }

    var permissao = await Geolocator.checkPermission();
    if (permissao == LocationPermission.denied) {
      permissao = await Geolocator.requestPermission();
    }
    if (permissao == LocationPermission.deniedForever) {
      // O Android não abre mais o pedido; a liberação precisa ser feita nas configurações.
      throw StateError(
        'Permita a localização nas configurações do aplicativo no celular.',
      );
    }
    if (permissao != LocationPermission.whileInUse &&
        permissao != LocationPermission.always) {
      throw StateError('Sem permissão, o mapa mostra apenas o atendimento.');
    }

    // Uma leitura pontual basta para a linha direta; não iniciamos rastreamento contínuo.
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
  }
}
