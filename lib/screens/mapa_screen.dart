import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../data/bairros.dart';
import '../data/registros_repository.dart';
import '../models/registro_animal.dart';
import 'detalhes_screen.dart';

/// Cor de cada situação no mapa (vermelho = vulnerável).
Color corDaSituacao(SituacaoAnimal s) => switch (s) {
  SituacaoAnimal.abandono => const Color(0xFFC62828),
  SituacaoAnimal.semTutor => const Color(0xFFEF6C00),
  SituacaoAnimal.comunitario => const Color(0xFFF9A825),
  SituacaoAnimal.comTutor => const Color(0xFF2E7D32),
  SituacaoAnimal.acolhidoOng => const Color(0xFF1565C0),
  SituacaoAnimal.larTemporario => const Color(0xFF6A1B9A),
};

enum _Filtro {
  todos('Todos'),
  vulneraveis('Vulneráveis'),
  atendimento('Precisam de atendimento'),
  naoCastrados('Não castrados');

  const _Filtro(this.rotulo);
  final String rotulo;

  bool aceita(RegistroAnimal r) => switch (this) {
    todos => true,
    vulneraveis => r.situacao.vulneravel,
    atendimento => r.precisaAtendimento,
    naoCastrados => r.castrado == Castrado.nao,
  };
}

/// Mapa de vulnerabilidade (item 3 do documento da Comissão):
/// bairros coloridos pela quantidade de animais vulneráveis e
/// um ponto por animal, com a cor da situação.
class MapaScreen extends StatefulWidget {
  const MapaScreen({super.key, required this.repo});

  final RegistrosRepository repo;

  @override
  State<MapaScreen> createState() => _MapaScreenState();
}

class _MapaScreenState extends State<MapaScreen> {
  _Filtro _filtro = _Filtro.todos;

  static const _centroGuarapuava = LatLng(-25.392, -51.462);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mapa do censo')),
      body: ListenableBuilder(
        listenable: widget.repo,
        builder: (context, _) {
          final todos = widget.repo.registros;
          final filtrados = todos.where(_filtro.aceita).toList();
          final comLocal = filtrados.where((r) => r.temLocalizacao).toList();

          // Quantos animais (do filtro atual) há em cada bairro,
          // para pintar o bairro mais forte onde há mais.
          final porBairro = <String, int>{};
          for (final r in filtrados) {
            porBairro[r.bairro] = (porBairro[r.bairro] ?? 0) + 1;
          }
          final maximo = porBairro.values.fold(0, (a, b) => a > b ? a : b);

          return Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                child: Row(
                  children: [
                    for (final f in _Filtro.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(f.rotulo),
                          selected: _filtro == f,
                          onSelected: (_) => setState(() => _filtro = f),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  '${filtrados.length} animais'
                  '${filtrados.length != comLocal.length ? ' (${filtrados.length - comLocal.length} sem GPS não aparecem no mapa)' : ''}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              Expanded(
                child: Stack(
                  children: [
                    FlutterMap(
                      options: const MapOptions(
                        initialCenter: _centroGuarapuava,
                        initialZoom: 13,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'br.com.camporeal.censo_animal',
                        ),
                        PolygonLayer(
                          polygons: [
                            for (final (nome, contorno)
                                in Bairros.oficiais.contornos)
                              Polygon(
                                points: [
                                  for (final (lng, lat) in contorno)
                                    LatLng(lat, lng),
                                ],
                                color: _corDoBairro(
                                  porBairro[nome] ?? 0,
                                  maximo,
                                ),
                                borderColor: Colors.black45,
                                borderStrokeWidth: 1,
                              ),
                          ],
                        ),
                        MarkerLayer(
                          markers: [
                            for (final r in comLocal)
                              Marker(
                                point: LatLng(r.latitude!, r.longitude!),
                                width: 22,
                                height: 22,
                                child: GestureDetector(
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => DetalhesScreen(
                                        registro: r,
                                        repo: widget.repo,
                                      ),
                                    ),
                                  ),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: corDaSituacao(r.situacao),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const Align(
                          alignment: Alignment.bottomRight,
                          child: ColoredBox(
                            color: Colors.white70,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 1,
                              ),
                              child: Text(
                                '© OpenStreetMap · Bairros: IBGE',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Positioned(left: 8, bottom: 8, child: _Legenda()),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Vermelho mais forte nos bairros com mais animais do filtro.
  static Color _corDoBairro(int quantidade, int maximo) {
    if (quantidade == 0 || maximo == 0) {
      return Colors.grey.withValues(alpha: 0.05);
    }
    final intensidade = 0.15 + 0.45 * quantidade / maximo;
    return const Color(0xFFC62828).withValues(alpha: intensidade);
  }
}

class _Legenda extends StatelessWidget {
  const _Legenda();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final s in SituacaoAnimal.values)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: corDaSituacao(s),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(s.rotulo, style: const TextStyle(fontSize: 11)),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
