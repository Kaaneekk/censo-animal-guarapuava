/// Modelo de um animal registrado pelo voluntário no censo.
library;

import 'dart:typed_data';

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

  /// Foto comprimida (JPEG). Guardada em bytes para funcionar no navegador e no celular.
  final Uint8List? foto;
}
