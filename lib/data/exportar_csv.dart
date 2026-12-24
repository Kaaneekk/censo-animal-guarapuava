import '../models/registro_animal.dart';

/// Gera uma planilha CSV com os registros, pronta para abrir no Excel.
///
/// - Separador ";" (padrão do Excel em português, que usa vírgula decimal).
/// - Começa com o BOM do UTF-8 para o Excel mostrar os acentos certo.
/// - A foto e o id do voluntário não vão para a planilha (dados pessoais).
String gerarCsv(List<RegistroAnimal> registros) {
  const colunas = [
    'Data',
    'Bairro',
    'Situação',
    'Fonte da informação',
    'Espécie',
    'Porte',
    'Sexo',
    'Idade aproximada',
    'Cor',
    'Raça',
    'Castrado',
    'Vacinação',
    'Saúde geral',
    'Ferimentos',
    'Sinais de doença',
    'Desnutrição',
    'Nome/apelido',
    'Observações',
    'Latitude',
    'Longitude',
    'Precisão GPS (m)',
  ];

  String simNao(bool v) => v ? 'Sim' : 'Não';
  String dois(int n) => n.toString().padLeft(2, '0');
  String data(DateTime d) =>
      '${dois(d.day)}/${dois(d.month)}/${d.year} ${dois(d.hour)}:${dois(d.minute)}';

  final linhas = <List<String>>[
    colunas,
    for (final r in registros)
      [
        data(r.dataHora),
        r.bairro,
        r.situacao.rotulo,
        r.fonte.rotulo,
        r.especie.rotulo,
        r.porte.rotulo,
        r.sexo.rotulo,
        r.idade.rotulo,
        r.cor.rotulo,
        r.racaRotulo,
        r.castrado.rotulo,
        r.vacinacao.rotulo,
        r.saude.rotulo,
        simNao(r.ferimentos),
        simNao(r.doenca),
        simNao(r.desnutricao),
        r.nome,
        r.observacao,
        r.latitude?.toStringAsFixed(6) ?? '',
        r.longitude?.toStringAsFixed(6) ?? '',
        r.precisao?.round().toString() ?? '',
      ],
  ];

  return '\uFEFF${linhas.map((l) => l.map(_celula).join(';')).join('\r\n')}\r\n';
}

/// Coloca aspas quando o texto tem ";", aspas ou quebra de linha.
String _celula(String valor) {
  if (valor.contains(';') || valor.contains('"') || valor.contains('\n')) {
    return '"${valor.replaceAll('"', '""')}"';
  }
  return valor;
}
