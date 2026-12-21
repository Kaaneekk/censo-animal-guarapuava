/// Modelo de um animal registrado pelo voluntário no censo.
library;

import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

enum Especie {
  cao('Cão'),
  gato('Gato');

  const Especie(this.rotulo);
  final String rotulo;
}

enum Porte {
  pequeno('Pequeno'),
  medio('Médio'),
  grande('Grande');

  const Porte(this.rotulo);
  final String rotulo;
}

enum Sexo {
  macho('Macho'),
  femea('Fêmea'),
  naoIdentificado('Não sei');

  const Sexo(this.rotulo);
  final String rotulo;
}

/// Lista fixa de cores, para os dados saírem padronizados
/// (no texto livre cada voluntário escrevia de um jeito).
enum Cor {
  caramelo('Caramelo'),
  preto('Preto'),
  branco('Branco'),
  marrom('Marrom'),
  cinza('Cinza'),
  bege('Bege'),
  rajado('Rajado / tigrado'),
  malhado('Malhado (2 ou mais cores)'),
  outra('Outra');

  const Cor(this.rotulo);
  final String rotulo;
}

enum Castrado {
  sim('Sim'),
  nao('Não'),
  naoSei('Não sei');

  const Castrado(this.rotulo);
  final String rotulo;
}

/// O caso mais difícil do censo: animal que tem casa mas vive solto na rua.
enum SituacaoTutor {
  semTutor('Sem tutor'),
  comTutor('Tem tutor, mas fica solto'),
  naoSei('Não sei');

  const SituacaoTutor(this.rotulo);
  final String rotulo;
}

enum EstadoSaude {
  bom('Bom'),
  regular('Regular'),
  ruim('Ferido ou doente');

  const EstadoSaude(this.rotulo);
  final String rotulo;
}

class RegistroAnimal {
  RegistroAnimal({
    required this.id,
    required this.especie,
    required this.porte,
    required this.sexo,
    required this.castrado,
    required this.cor,
    required this.saude,
    required this.tutor,
    required this.bairro,
    required this.dataHora,
    this.observacao = '',
    this.nome = '',
    this.criadoPor = '',
    this.foto,
  });

  final String id;
  final Especie especie;
  final Porte porte;
  final Sexo sexo;
  final Castrado castrado;
  final Cor cor;
  final EstadoSaude saude;
  final SituacaoTutor tutor;
  final String bairro;
  final DateTime dataHora;
  final String observacao;

  /// Nome ou apelido, se o voluntário souber (opcional).
  final String nome;

  /// Id (uid) do voluntário que fez o registro.
  final String criadoPor;

  /// Foto comprimida (JPEG). Guardada em bytes para funcionar no navegador e no celular.
  final Uint8List? foto;

  /// Converte para o formato salvo no Firestore.
  /// Os enums são salvos pelo nome (ex.: 'cao'), que não muda se o rótulo mudar.
  Map<String, dynamic> toMap() => {
        'especie': especie.name,
        'porte': porte.name,
        'sexo': sexo.name,
        'castrado': castrado.name,
        'cor': cor.name,
        'saude': saude.name,
        'tutor': tutor.name,
        'bairro': bairro,
        'dataHora': Timestamp.fromDate(dataHora),
        'observacao': observacao,
        'nome': nome,
        'criadoPor': criadoPor,
        // Provisório: a foto vai junto no documento (limite de 1 MB).
        // Na sprint 2 ela passa para o Cloud Storage.
        'foto': foto == null ? null : Blob(foto!),
      };

  /// Monta o registro a partir de um documento do Firestore.
  factory RegistroAnimal.fromMap(String id, Map<String, dynamic> m) =>
      RegistroAnimal(
        id: id,
        especie: Especie.values.byName(m['especie'] as String),
        porte: Porte.values.byName(m['porte'] as String),
        sexo: Sexo.values.byName(m['sexo'] as String),
        castrado: Castrado.values.byName(m['castrado'] as String),
        cor: Cor.values.byName(m['cor'] as String),
        saude: EstadoSaude.values.byName(m['saude'] as String),
        tutor: SituacaoTutor.values.byName(m['tutor'] as String),
        bairro: m['bairro'] as String,
        dataHora: (m['dataHora'] as Timestamp).toDate(),
        observacao: (m['observacao'] as String?) ?? '',
        nome: (m['nome'] as String?) ?? '',
        criadoPor: (m['criadoPor'] as String?) ?? '',
        foto: (m['foto'] as Blob?)?.bytes,
      );
}
