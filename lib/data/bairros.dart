import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// Bairros oficiais de Guarapuava (IBGE, Malha de Bairros do Censo 2022),
/// usados para descobrir o bairro a partir do GPS — funciona sem internet,
/// porque o arquivo vai dentro do app (assets/bairros_guarapuava.geojson).
class Bairros {
  Bairros._(this._lista);

  /// Para quando o ponto não cai em nenhum bairro (distritos e área rural).
  static const foraDaArea = 'Fora da área urbana (distrito/rural)';

  static Bairros _oficiais = Bairros._(const []);

  /// Bairros carregados na abertura do app (lista vazia até carregar).
  static Bairros get oficiais => _oficiais;

  /// Lê o arquivo de bairros. Chamado uma vez no main().
  static Future<void> carregar() async {
    final texto = await rootBundle.loadString(
      'assets/bairros_guarapuava.geojson',
    );
    _oficiais = Bairros.deGeoJson(texto);
  }

  /// Monta a partir do texto GeoJSON (também usado nos testes).
  factory Bairros.deGeoJson(String texto) {
    final json = jsonDecode(texto) as Map<String, dynamic>;
    final lista = <_Bairro>[];
    for (final f in json['features'] as List) {
      final nome = (f['properties'] as Map)['nome'] as String;
      final geo = f['geometry'] as Map;
      final poligonos = switch (geo['type']) {
        'Polygon' => [geo['coordinates'] as List],
        'MultiPolygon' => (geo['coordinates'] as List).cast<List>(),
        _ => <List>[],
      };
      for (final p in poligonos) {
        lista.add(
          _Bairro(nome, [
            for (final anel in p)
              [
                for (final ponto in anel as List)
                  (
                    (ponto as List)[0].toDouble() as double,
                    ponto[1].toDouble() as double,
                  ),
              ],
          ]),
        );
      }
    }
    return Bairros._(lista);
  }

  final List<_Bairro> _lista;

  /// Nomes em ordem alfabética, sem repetição.
  List<String> get nomes =>
      (_lista.map((b) => b.nome).toSet().toList()
        ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase())));

  /// Contorno externo de cada bairro, como pares (longitude, latitude),
  /// para desenhar no mapa.
  List<(String, List<(double, double)>)> get contornos => [
    for (final b in _lista) (b.nome, b.aneis.first),
  ];

  /// Bairro onde está o ponto, ou null se estiver fora de todos.
  String? encontrar(double latitude, double longitude) {
    for (final b in _lista) {
      if (b.contem(longitude, latitude)) return b.nome;
    }
    return null;
  }
}

/// Um polígono de bairro: o primeiro anel é o contorno, os outros são buracos.
class _Bairro {
  _Bairro(this.nome, this.aneis) {
    for (final (x, y) in aneis.first) {
      if (x < _minX) _minX = x;
      if (x > _maxX) _maxX = x;
      if (y < _minY) _minY = y;
      if (y > _maxY) _maxY = y;
    }
  }

  final String nome;
  final List<List<(double, double)>> aneis;
  double _minX = double.infinity, _maxX = -double.infinity;
  double _minY = double.infinity, _maxY = -double.infinity;

  bool contem(double x, double y) {
    // Teste rápido: fora do retângulo do bairro, nem precisa conferir.
    if (x < _minX || x > _maxX || y < _minY || y > _maxY) return false;
    if (!_dentroDoAnel(aneis.first, x, y)) return false;
    for (final buraco in aneis.skip(1)) {
      if (_dentroDoAnel(buraco, x, y)) return false;
    }
    return true;
  }

  /// Algoritmo do "raio": conta quantas vezes uma linha horizontal saindo
  /// do ponto cruza o contorno. Número ímpar = dentro.
  static bool _dentroDoAnel(List<(double, double)> anel, double x, double y) {
    var dentro = false;
    for (var i = 0, j = anel.length - 1; i < anel.length; j = i++) {
      final (xi, yi) = anel[i];
      final (xj, yj) = anel[j];
      final cruza =
          (yi > y) != (yj > y) && x < (xj - xi) * (y - yi) / (yj - yi) + xi;
      if (cruza) dentro = !dentro;
    }
    return dentro;
  }
}
