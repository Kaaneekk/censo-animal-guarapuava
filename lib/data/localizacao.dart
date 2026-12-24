import 'package:geolocator/geolocator.dart';

/// Resultado da tentativa de pegar a localização do aparelho.
class ResultadoLocalizacao {
  const ResultadoLocalizacao.ok(this.latitude, this.longitude, this.precisao)
    : erro = null;
  const ResultadoLocalizacao.falha(this.erro)
    : latitude = null,
      longitude = null,
      precisao = null;

  final double? latitude;
  final double? longitude;

  /// Precisão em metros (quanto menor, melhor).
  final double? precisao;

  /// Mensagem para o voluntário quando não deu certo.
  final String? erro;

  bool get sucesso => erro == null;
}

/// Pega a posição atual do celular (GPS), pedindo permissão se precisar.
/// Nunca lança erro: sempre devolve um resultado com sucesso ou com a
/// mensagem do que deu errado.
Future<ResultadoLocalizacao> obterLocalizacao() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return const ResultadoLocalizacao.falha(
        'A localização do celular está desligada.',
      );
    }

    var permissao = await Geolocator.checkPermission();
    if (permissao == LocationPermission.denied) {
      permissao = await Geolocator.requestPermission();
    }
    if (permissao == LocationPermission.denied) {
      return const ResultadoLocalizacao.falha(
        'Permissão de localização negada.',
      );
    }
    if (permissao == LocationPermission.deniedForever) {
      return const ResultadoLocalizacao.falha(
        'Localização bloqueada. Libere nas configurações do celular.',
      );
    }

    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    );
    return ResultadoLocalizacao.ok(pos.latitude, pos.longitude, pos.accuracy);
  } catch (e) {
    return const ResultadoLocalizacao.falha(
      'Não foi possível pegar a localização.',
    );
  }
}
