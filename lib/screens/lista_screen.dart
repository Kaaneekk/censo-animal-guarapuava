import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../data/registros_repository.dart';
import '../models/registro_animal.dart';
import '../widgets/icone_especie.dart';
import 'detalhes_screen.dart';

class ListaScreen extends StatelessWidget {
  const ListaScreen({
    super.key,
    required this.repo,
    this.titulo = 'Registros',
    this.filtro,
  });

  final RegistrosRepository repo;
  final String titulo;

  /// Se informado, mostra só os registros que passam no filtro.
  final bool Function(RegistroAnimal)? filtro;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titulo)),
      body: ListenableBuilder(
        listenable: repo,
        builder: (context, _) {
          final registros = filtro == null
              ? repo.registros
              : repo.registros.where(filtro!).toList();
          if (registros.isEmpty) {
            return const Center(child: Text('Nenhum animal registrado ainda.'));
          }
          return ListView.separated(
            itemCount: registros.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final r = registros[i];
              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: r.foto != null ? MemoryImage(r.foto!) : null,
                  child: r.foto == null
                      ? FaIcon(iconeDaEspecie(r.especie), size: 18)
                      : null,
                ),
                title: Text(
                  '${r.nome.isNotEmpty ? '${r.nome} · ' : ''}'
                  '${r.especie.rotulo} · ${r.porte.rotulo} · ${r.cor.rotulo}',
                ),
                subtitle: Text(
                  '${r.bairro} · ${r.situacao.rotulo}'
                  '${r.castrado == Castrado.sim ? ' · Castrado' : ''}'
                  '\n${_formatarData(r.dataHora)}',
                ),
                isThreeLine: true,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => DetalhesScreen(registro: r, repo: repo),
                  ),
                ),
                trailing: r.precisaAtendimento
                    ? Icon(
                        Icons.healing,
                        color: Theme.of(context).colorScheme.error,
                      )
                    : null,
              );
            },
          );
        },
      ),
    );
  }

  static String _formatarData(DateTime d) {
    String dois(int n) => n.toString().padLeft(2, '0');
    return '${dois(d.day)}/${dois(d.month)} às ${dois(d.hour)}:${dois(d.minute)}';
  }
}
