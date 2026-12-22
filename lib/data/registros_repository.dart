import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../models/registro_animal.dart';

/// Registros do censo, salvos no Cloud Firestore (coleção `registros`).
///
/// A tela não fala com o Firestore direto: ela usa este repositório,
/// que escuta o banco e avisa as telas (notifyListeners) quando algo muda.
/// Com a persistência offline ligada, o registro aparece na hora mesmo
/// sem internet e é enviado quando a conexão volta.
class RegistrosRepository extends ChangeNotifier {
  RegistrosRepository(this._db) {
    _assinatura = _colecao
        .orderBy('dataHora', descending: true)
        .snapshots()
        .listen(_atualizar, onError: (Object e) {
      erro = e.toString();
      notifyListeners();
    });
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

  final FirebaseFirestore _db;
  late final StreamSubscription<QuerySnapshot<Map<String, dynamic>>>
      _assinatura;
  final List<RegistroAnimal> _registros = [];

  /// Fica true até a primeira resposta do banco.
  bool carregando = true;

  /// Mensagem de erro do banco, se houver.
  String? erro;

  /// Último bairro usado no cadastro. Na rua o voluntário registra vários
  /// animais seguidos no mesmo bairro (até o GPS preencher sozinho).
  String? ultimoBairro;

  CollectionReference<Map<String, dynamic>> get _colecao =>
      _db.collection('registros');

  void _atualizar(QuerySnapshot<Map<String, dynamic>> snap) {
    _registros
      ..clear()
      ..addAll(snap.docs.map((d) => RegistroAnimal.fromMap(d.id, d.data())));
    carregando = false;
    erro = null;
    notifyListeners();
  }

  /// Mais recentes primeiro.
  List<RegistroAnimal> get registros => List.unmodifiable(_registros);

  int get total => _registros.length;

  int contarEspecie(Especie especie) =>
      _registros.where((r) => r.especie == especie).length;

  /// Conta os registros que atendem a uma condição.
  int contar(bool Function(RegistroAnimal) condicao) =>
      _registros.where(condicao).length;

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

  /// Salva o registro. Não espera o servidor responder: o Firestore guarda
  /// localmente na hora e sincroniza sozinho (importante na rua, sem sinal).
  void adicionar(RegistroAnimal registro) {
    unawaited(_colecao.doc(registro.id).set(registro.toMap()));
  }

  /// Gera um id novo de documento (funciona offline).
  String novoId() => _colecao.doc().id;

  @override
  void dispose() {
    _assinatura.cancel();
    super.dispose();
  }
}
