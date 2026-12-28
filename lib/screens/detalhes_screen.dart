import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../data/registros_repository.dart';
import '../models/registro_animal.dart';
import '../widgets/icone_especie.dart';
import '../widgets/mapa_ponto.dart';
import 'cadastro_screen.dart';

/// Mostra todos os dados de um animal registrado.
class DetalhesScreen extends StatelessWidget {
  const DetalhesScreen({super.key, required this.registro, required this.repo});

  final RegistroAnimal registro;
  final RegistrosRepository repo;

  @override
  Widget build(BuildContext context) {
    // Escuta o repositório para mostrar a versão mais nova (depois de corrigir).
    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) =>
          _conteudo(context, repo.porId(registro.id) ?? registro),
    );
  }

  Future<void> _apagar(BuildContext context, RegistroAnimal r) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Apagar registro?'),
        content: const Text('Essa ação não pode ser desfeita.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Apagar'),
          ),
        ],
      ),
    );
    if (confirmou != true || !context.mounted) return;
    final mensageiro = ScaffoldMessenger.of(context);
    repo.apagar(r.id).catchError((Object e) {
      mensageiro.showSnackBar(
        SnackBar(content: Text('O registro não foi apagado: $e')),
      );
    });
    Navigator.of(context).pop();
    mensageiro.showSnackBar(const SnackBar(content: Text('Registro apagado')));
  }

  Widget _conteudo(BuildContext context, RegistroAnimal r) {
    final cores = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          r.nome.isNotEmpty ? r.nome : '${r.especie.rotulo} · ${r.cor.rotulo}',
        ),
        actions: [
          if (repo.podeEditar) ...[
            IconButton(
              tooltip: 'Corrigir',
              icon: const Icon(Icons.edit),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => CadastroScreen(
                    repo: repo,
                    usuarioAtual: repo.usuarioAtual,
                    existente: r,
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Apagar',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _apagar(context, r),
            ),
          ],
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 260,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: cores.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: r.foto != null
                ? Image.memory(r.foto!, fit: BoxFit.contain)
                : Center(child: FaIcon(iconeDaEspecie(r.especie), size: 64)),
          ),
          const SizedBox(height: 16),
          if (r.temLocalizacao) ...[
            MapaPonto(latitude: r.latitude!, longitude: r.longitude!),
            const SizedBox(height: 8),
          ],
          if (r.nome.isNotEmpty)
            _Linha(Icons.badge_outlined, 'Nome ou apelido', r.nome),
          _Linha(Icons.location_on_outlined, 'Bairro', r.bairro),
          _Linha(
            Icons.home_outlined,
            'Situação',
            '${r.situacao.rotulo}\nInformação: ${r.fonte.rotulo}',
          ),
          _Linha(Icons.category_outlined, 'Espécie', r.especie.rotulo),
          _Linha(Icons.straighten, 'Porte', r.porte.rotulo),
          _Linha(Icons.wc, 'Sexo', r.sexo.rotulo),
          _Linha(Icons.cake_outlined, 'Idade aproximada', r.idade.rotulo),
          _Linha(Icons.palette_outlined, 'Cor / pelagem', r.cor.rotulo),
          _Linha(Icons.pets, 'Raça', r.racaRotulo),
          _Linha(Icons.content_cut, 'Castrado', r.castrado.rotulo),
          _Linha(Icons.vaccines_outlined, 'Vacinação', r.vacinacao.rotulo),
          _Linha(
            Icons.healing,
            'Saúde',
            [r.saude.rotulo, ...r.problemasSaude].join(' · '),
          ),
          _Linha(Icons.schedule, 'Registrado em', _formatarData(r.dataHora)),
          if (r.observacao.isNotEmpty)
            _Linha(Icons.notes, 'Observações', r.observacao),
        ],
      ),
    );
  }

  static String _formatarData(DateTime d) {
    String dois(int n) => n.toString().padLeft(2, '0');
    return '${dois(d.day)}/${dois(d.month)}/${d.year} às '
        '${dois(d.hour)}:${dois(d.minute)}';
  }
}

class _Linha extends StatelessWidget {
  const _Linha(this.icone, this.rotulo, this.valor);

  final IconData icone;
  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icone),
    title: Text(rotulo),
    subtitle: Text(valor, style: Theme.of(context).textTheme.bodyLarge),
  );
}
