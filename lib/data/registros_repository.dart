import 'package:material_ui/material_ui.dart';

import '../models/registro_animal.dart';

/// Guarda os registros em memória (protótipo).
/// Em janeiro será trocado pelo Cloud Firestore, com funcionamento offline.
class RegistrosRepository extends ChangeNotifier {
  RegistrosRepository() {
    _registros.addAll(_exemplos());
  }

  /// Lista de exemplo. A lista oficial virá do mapa de bairros da comissão.
  static const bairros = [
    'Centro',
    'Batel',
    'Trianon',
    'Santa Cruz',
    'Primavera',
    'Boqueirão',
    'Morro Alto',
    'Vila Carli',
    'Bonsucesso',
    'Industrial',
  ];

  final List<RegistroAnimal> _registros = [];

  /// Mais recentes primeiro.
  List<RegistroAnimal> get registros => List.unmodifiable(_registros);

  int get total => _registros.length;

  int contarEspecie(Especie especie) =>
      _registros.where((r) => r.especie == especie).length;

  int contarTutor(SituacaoTutor tutor) =>
      _registros.where((r) => r.tutor == tutor).length;

  /// Totais por bairro, do maior para o menor.
  List<MapEntry<String, int>> get totaisPorBairro {
    final mapa = <String, int>{};
    for (final r in _registros) {
      mapa[r.bairro] = (mapa[r.bairro] ?? 0) + 1;
    }
    final lista = mapa.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return lista;
  }

  void adicionar(RegistroAnimal registro) {
    _registros.insert(0, registro);
    notifyListeners();
  }

  String novoId() => DateTime.now().microsecondsSinceEpoch.toString();

  static List<RegistroAnimal> _exemplos() {
    final agora = DateTime.now();
    RegistroAnimal r(
      int i,
      Especie e,
      Porte p,
      Sexo s,
      Cor cor,
      EstadoSaude saude,
      SituacaoTutor t,
      String bairro, {
      Castrado castrado = Castrado.naoSei,
    }) => RegistroAnimal(
      id: 'exemplo-$i',
      especie: e,
      porte: p,
      sexo: s,
      castrado: castrado,
      cor: cor,
      saude: saude,
      tutor: t,
      bairro: bairro,
      dataHora: agora.subtract(Duration(hours: i * 3)),
    );

    return [
      r(
        1,
        Especie.cao,
        Porte.medio,
        Sexo.macho,
        Cor.caramelo,
        EstadoSaude.bom,
        SituacaoTutor.semTutor,
        'Centro',
      ),
      r(
        2,
        Especie.cao,
        Porte.grande,
        Sexo.femea,
        Cor.preto,
        EstadoSaude.regular,
        SituacaoTutor.comTutor,
        'Batel',
        castrado: Castrado.sim,
      ),
      r(
        3,
        Especie.gato,
        Porte.pequeno,
        Sexo.naoIdentificado,
        Cor.rajado,
        EstadoSaude.bom,
        SituacaoTutor.naoSei,
        'Centro',
      ),
      r(
        4,
        Especie.cao,
        Porte.pequeno,
        Sexo.femea,
        Cor.malhado,
        EstadoSaude.ruim,
        SituacaoTutor.semTutor,
        'Primavera',
      ),
      r(
        5,
        Especie.cao,
        Porte.medio,
        Sexo.macho,
        Cor.caramelo,
        EstadoSaude.bom,
        SituacaoTutor.comTutor,
        'Santa Cruz',
        castrado: Castrado.nao,
      ),
      r(
        6,
        Especie.gato,
        Porte.pequeno,
        Sexo.femea,
        Cor.malhado,
        EstadoSaude.bom,
        SituacaoTutor.semTutor,
        'Centro',
      ),
    ];
  }
}
