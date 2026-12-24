/// Perfis de acesso pedidos pela Comissão.
enum Papel {
  /// Cadastra animais e vê a lista.
  voluntario('Voluntário'),

  /// Também vê o painel de indicadores e o mapa.
  coordenador('Coordenador'),

  /// Também aprova voluntários e define perfis.
  admin('Administrador');

  const Papel(this.rotulo);
  final String rotulo;

  bool get vePainel => this == coordenador || this == admin;
  bool get gerenciaVoluntarios => this == admin;

  /// Lê o perfil salvo no Firestore (sem perfil = voluntário).
  static Papel deNome(Object? nome) =>
      Papel.values.asNameMap()[nome] ?? Papel.voluntario;
}
