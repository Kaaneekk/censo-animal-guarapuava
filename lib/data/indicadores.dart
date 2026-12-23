import '../models/registro_animal.dart';

/// Números do painel da Comissão, calculados a partir dos registros.
/// Classe "pura" (sem tela e sem banco) para ser fácil de testar.
class Indicadores {
  Indicadores.de(List<RegistroAnimal> registros)
      : total = registros.length,
        caes = _contar(registros, (r) => r.especie == Especie.cao),
        gatos = _contar(registros, (r) => r.especie == Especie.gato),
        castrados = _contar(registros, (r) => r.castrado == Castrado.sim),
        naoCastrados = _contar(registros, (r) => r.castrado == Castrado.nao),
        vacinados =
            _contar(registros, (r) => r.vacinacao == Vacinacao.vacinado),
        vulneraveis = _contar(registros, (r) => r.situacao.vulneravel),
        precisamAtendimento =
            _contar(registros, (r) => r.precisaAtendimento),
        ferimentos = _contar(registros, (r) => r.ferimentos),
        doenca = _contar(registros, (r) => r.doenca),
        desnutricao = _contar(registros, (r) => r.desnutricao),
        porSituacao = {
          for (final s in SituacaoAnimal.values)
            s: _contar(registros, (r) => r.situacao == s),
        },
        porBairro = _porBairro(registros);

  final int total;
  final int caes;
  final int gatos;
  final int castrados;
  final int naoCastrados;
  final int vacinados;
  final int vulneraveis;
  final int precisamAtendimento;
  final int ferimentos;
  final int doenca;
  final int desnutricao;
  final Map<SituacaoAnimal, int> porSituacao;

  /// Um resumo por bairro, do bairro com mais animais para o com menos.
  final List<ResumoBairro> porBairro;

  int get castracaoDesconhecida => total - castrados - naoCastrados;

  /// Percentual (0 a 100) de [parte] sobre o total. Zero se não há registros.
  double pct(int parte) => total == 0 ? 0 : parte * 100 / total;

  static int _contar(
          List<RegistroAnimal> lista, bool Function(RegistroAnimal) cond) =>
      lista.where(cond).length;

  static List<ResumoBairro> _porBairro(List<RegistroAnimal> lista) {
    final grupos = <String, List<RegistroAnimal>>{};
    for (final r in lista) {
      grupos.putIfAbsent(r.bairro, () => []).add(r);
    }
    final resumos = [
      for (final e in grupos.entries)
        ResumoBairro(
          bairro: e.key,
          total: e.value.length,
          naoCastrados:
              _contar(e.value, (r) => r.castrado == Castrado.nao),
          vulneraveis: _contar(e.value, (r) => r.situacao.vulneravel),
          comunitarios: _contar(
              e.value, (r) => r.situacao == SituacaoAnimal.comunitario),
          precisamAtendimento: _contar(e.value, (r) => r.precisaAtendimento),
        ),
    ]..sort((a, b) => b.total.compareTo(a.total));
    return resumos;
  }
}

class ResumoBairro {
  const ResumoBairro({
    required this.bairro,
    required this.total,
    required this.naoCastrados,
    required this.vulneraveis,
    required this.comunitarios,
    required this.precisamAtendimento,
  });

  final String bairro;
  final int total;
  final int naoCastrados;
  final int vulneraveis;
  final int comunitarios;
  final int precisamAtendimento;
}
