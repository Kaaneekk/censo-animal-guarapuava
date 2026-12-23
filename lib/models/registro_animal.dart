/// Modelo de um animal registrado pelo voluntário no censo.
///
/// Campos definidos a partir do documento da Comissão
/// (docs/CENSO ANIMAL.pdf, recebido em 22/12/2026).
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

enum Idade {
  filhote('Filhote'),
  jovem('Jovem'),
  adulto('Adulto'),
  idoso('Idoso'),
  naoSei('Não sei');

  const Idade(this.rotulo);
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

enum Vacinacao {
  vacinado('Vacinado'),
  naoVacinado('Não vacinado'),
  naoSei('Não sei');

  const Vacinacao(this.rotulo);
  final String rotulo;
}

/// Condição geral aparente de saúde.
enum EstadoSaude {
  bom('Bom'),
  regular('Regular'),
  ruim('Ruim');

  const EstadoSaude(this.rotulo);
  final String rotulo;
}

/// Situação do animal — o ponto mais importante para a Comissão.
/// "Não podemos confundir um animal que circula livremente com um
/// animal abandonado."
enum SituacaoAnimal {
  comTutor('Com tutor identificado'),
  comunitario('Comunitário'),
  semTutor('Sem tutor identificado'),
  abandono('Em situação de abandono'),
  acolhidoOng('Acolhido por ONG ou protetor'),
  larTemporario('Em lar temporário');

  const SituacaoAnimal(this.rotulo);
  final String rotulo;

  /// Situações que indicam vulnerabilidade (para o painel da Comissão).
  bool get vulneravel => this == semTutor || this == abandono;
}

/// De onde veio a informação sobre a situação do animal.
enum FonteInformacao {
  confirmada('Confirmada'),
  observada('Observada pelo voluntário'),
  relatada('Relatada por terceiros');

  const FonteInformacao(this.rotulo);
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
    required this.situacao,
    required this.bairro,
    required this.dataHora,
    this.idade = Idade.naoSei,
    this.raca = '',
    this.vacinacao = Vacinacao.naoSei,
    this.ferimentos = false,
    this.doenca = false,
    this.desnutricao = false,
    this.fonte = FonteInformacao.observada,
    this.observacao = '',
    this.nome = '',
    this.criadoPor = '',
    this.latitude,
    this.longitude,
    this.precisao,
    this.foto,
  });

  final String id;
  final Especie especie;
  final Porte porte;
  final Sexo sexo;
  final Idade idade;
  final Castrado castrado;
  final Vacinacao vacinacao;
  final Cor cor;

  /// Raça quando identificável. Vazio = SRD (sem raça definida).
  final String raca;

  final EstadoSaude saude;
  final bool ferimentos;
  final bool doenca;
  final bool desnutricao;

  final SituacaoAnimal situacao;
  final FonteInformacao fonte;

  final String bairro;
  final DateTime dataHora;
  final String observacao;

  /// Nome ou apelido, se o voluntário souber (opcional).
  final String nome;

  /// Id (uid) do voluntário que fez o registro.
  final String criadoPor;

  /// Localização GPS onde o animal foi visto (pode faltar se o GPS falhar).
  final double? latitude;
  final double? longitude;

  /// Precisão do GPS em metros.
  final double? precisao;

  bool get temLocalizacao => latitude != null && longitude != null;

  /// Foto comprimida (JPEG). Guardada em bytes para funcionar no navegador e no celular.
  final Uint8List? foto;

  /// Texto da raça para exibir ("SRD" quando não informada).
  String get racaRotulo => raca.isEmpty ? 'SRD' : raca;

  /// Problemas de saúde marcados, em texto (ex.: "Ferimentos, Desnutrição").
  List<String> get problemasSaude => [
        if (ferimentos) 'Ferimentos',
        if (doenca) 'Doença',
        if (desnutricao) 'Desnutrição',
      ];

  /// Precisa de atendimento veterinário (para o painel e o mapa).
  bool get precisaAtendimento =>
      saude == EstadoSaude.ruim || problemasSaude.isNotEmpty;

  /// Converte para o formato salvo no Firestore.
  /// Os enums são salvos pelo nome (ex.: 'cao'), que não muda se o rótulo mudar.
  Map<String, dynamic> toMap() => {
        'especie': especie.name,
        'porte': porte.name,
        'sexo': sexo.name,
        'idade': idade.name,
        'castrado': castrado.name,
        'vacinacao': vacinacao.name,
        'cor': cor.name,
        'raca': raca,
        'saude': saude.name,
        'ferimentos': ferimentos,
        'doenca': doenca,
        'desnutricao': desnutricao,
        'situacao': situacao.name,
        'fonte': fonte.name,
        'bairro': bairro,
        'dataHora': Timestamp.fromDate(dataHora),
        'observacao': observacao,
        'nome': nome,
        'criadoPor': criadoPor,
        'local': temLocalizacao ? GeoPoint(latitude!, longitude!) : null,
        'precisao': precisao,
        // Provisório: a foto vai junto no documento (limite de 1 MB).
        // Na sprint 2 ela passa para o Cloud Storage.
        'foto': foto == null ? null : Blob(foto!),
      };

  /// Monta o registro a partir de um documento do Firestore.
  /// Tolerante: registros antigos (sem os campos novos) ganham valores padrão.
  factory RegistroAnimal.fromMap(String id, Map<String, dynamic> m) =>
      RegistroAnimal(
        id: id,
        especie: _enum(Especie.values, m['especie'], Especie.cao),
        porte: _enum(Porte.values, m['porte'], Porte.medio),
        sexo: _enum(Sexo.values, m['sexo'], Sexo.naoIdentificado),
        idade: _enum(Idade.values, m['idade'], Idade.naoSei),
        castrado: _enum(Castrado.values, m['castrado'], Castrado.naoSei),
        vacinacao: _enum(Vacinacao.values, m['vacinacao'], Vacinacao.naoSei),
        cor: _enum(Cor.values, m['cor'], Cor.outra),
        raca: (m['raca'] as String?) ?? '',
        saude: _enum(EstadoSaude.values, m['saude'], EstadoSaude.bom),
        ferimentos: m['ferimentos'] == true,
        doenca: m['doenca'] == true,
        desnutricao: m['desnutricao'] == true,
        situacao: _enum(SituacaoAnimal.values, m['situacao'],
            SituacaoAnimal.semTutor),
        fonte: _enum(FonteInformacao.values, m['fonte'],
            FonteInformacao.observada),
        bairro: (m['bairro'] as String?) ?? '',
        dataHora: (m['dataHora'] as Timestamp).toDate(),
        observacao: (m['observacao'] as String?) ?? '',
        nome: (m['nome'] as String?) ?? '',
        criadoPor: (m['criadoPor'] as String?) ?? '',
        latitude: (m['local'] as GeoPoint?)?.latitude,
        longitude: (m['local'] as GeoPoint?)?.longitude,
        precisao: (m['precisao'] as num?)?.toDouble(),
        foto: (m['foto'] as Blob?)?.bytes,
      );

  /// Lê um enum pelo nome; se não existir (registro antigo), usa o padrão.
  static T _enum<T extends Enum>(List<T> valores, Object? nome, T padrao) =>
      valores.asNameMap()[nome] ?? padrao;
}
