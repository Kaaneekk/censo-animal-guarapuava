import 'package:material_ui/material_ui.dart';

import '../data/exportar_csv.dart';
import '../data/indicadores.dart';
import '../data/registros_repository.dart';
import '../models/registro_animal.dart';
import '../plataforma/baixar_arquivo.dart';

/// Painel de indicadores para a Comissão (item 4 do documento da Comissão).
class PainelScreen extends StatelessWidget {
  const PainelScreen({super.key, required this.repo});

  final RegistrosRepository repo;

  void _exportar(BuildContext context) => _exportarRegistros(context, repo);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Painel da Comissão'),
        actions: [
          IconButton(
            tooltip: 'Baixar planilha (CSV)',
            icon: const Icon(Icons.download),
            onPressed: () => _exportar(context),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: repo,
        builder: (context, _) {
          final ind = Indicadores.de(repo.registros);
          if (ind.total == 0) {
            return const Center(child: Text('Ainda não há registros.'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _Secao('Visão geral', [
                _Numeros([
                  ('Total', ind.total),
                  ('Cães', ind.caes),
                  ('Gatos', ind.gatos),
                ]),
              ]),
              _Secao('Castração', [
                _Barra('Castrados', ind.castrados, ind),
                _Barra('Não castrados', ind.naoCastrados, ind),
                _Barra('Não se sabe', ind.castracaoDesconhecida, ind),
              ]),
              _Secao('Situação dos animais', [
                for (final s in SituacaoAnimal.values)
                  _Barra(
                    s.rotulo,
                    ind.porSituacao[s]!,
                    ind,
                    destaque: s.vulneravel,
                  ),
              ]),
              _Secao('Saúde e vacinação', [
                _Barra(
                  'Precisam de atendimento veterinário',
                  ind.precisamAtendimento,
                  ind,
                  destaque: true,
                ),
                _Barra('Com ferimentos', ind.ferimentos, ind),
                _Barra('Com sinais de doença', ind.doenca, ind),
                _Barra('Com desnutrição', ind.desnutricao, ind),
                _Barra('Vacinados (informado)', ind.vacinados, ind),
              ]),
              _Secao('Por bairro', [_TabelaBairros(ind.porBairro)]),
            ],
          );
        },
      ),
    );
  }
}

/// Baixa todos os registros numa planilha (abre no Excel).
void _exportarRegistros(BuildContext context, RegistrosRepository repo) {
  final hoje = DateTime.now();
  String dois(int n) => n.toString().padLeft(2, '0');
  final nome =
      'censo-animal-${hoje.year}-${dois(hoje.month)}-${dois(hoje.day)}.csv';
  final ok = baixarArquivo(
    nome,
    gerarCsv(repo.registros),
    'text/csv;charset=utf-8',
  );
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        ok
            ? 'Planilha baixada: $nome (${repo.total} registros)'
            : 'Exportação disponível só no navegador por enquanto.',
      ),
    ),
  );
}

class _Secao extends StatelessWidget {
  const _Secao(this.titulo, this.filhos);

  final String titulo;
  final List<Widget> filhos;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(titulo, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ...filhos,
          ],
        ),
      ),
    );
  }
}

class _Numeros extends StatelessWidget {
  const _Numeros(this.itens);

  final List<(String, int)> itens;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final (rotulo, valor) in itens)
          Expanded(
            child: Column(
              children: [
                Text(
                  '$valor',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                Text(rotulo),
              ],
            ),
          ),
      ],
    );
  }
}

/// Uma linha com rótulo, quantidade, percentual e uma barra proporcional.
class _Barra extends StatelessWidget {
  const _Barra(this.rotulo, this.valor, this.ind, {this.destaque = false});

  final String rotulo;
  final int valor;
  final Indicadores ind;
  final bool destaque;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final pct = ind.pct(valor);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(rotulo)),
              Text('$valor  (${pct.toStringAsFixed(0)}%)'),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: pct / 100,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
            color: destaque ? cores.error : cores.primary,
            backgroundColor: cores.surfaceContainerHighest,
          ),
        ],
      ),
    );
  }
}

class _TabelaBairros extends StatelessWidget {
  const _TabelaBairros(this.bairros);

  final List<ResumoBairro> bairros;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 20,
        columns: const [
          DataColumn(label: Text('Bairro')),
          DataColumn(label: Text('Total'), numeric: true),
          DataColumn(label: Text('Não\ncastrados'), numeric: true),
          DataColumn(label: Text('Vulne-\nráveis'), numeric: true),
          DataColumn(label: Text('Comuni-\ntários'), numeric: true),
          DataColumn(label: Text('Precisam\natendimento'), numeric: true),
        ],
        rows: [
          for (final b in bairros)
            DataRow(
              cells: [
                DataCell(Text(b.bairro)),
                DataCell(Text('${b.total}')),
                DataCell(Text('${b.naoCastrados}')),
                DataCell(Text('${b.vulneraveis}')),
                DataCell(Text('${b.comunitarios}')),
                DataCell(Text('${b.precisamAtendimento}')),
              ],
            ),
        ],
      ),
    );
  }
}
