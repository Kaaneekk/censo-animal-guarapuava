import 'package:material_ui/material_ui.dart';

import '../data/registros_repository.dart';
import '../models/registro_animal.dart';
import 'detalhes_screen.dart';

class ListaScreen extends StatelessWidget {
  const ListaScreen({super.key, required this.repo});

  final RegistrosRepository repo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registros')),
      body: ListenableBuilder(
        listenable: repo,
        builder: (context, _) {
          final registros = repo.registros;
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
                  child: Icon(
                      r.especie == Especie.cao ? Icons.pets : Icons.cruelty_free),
                ),
                title: Text('${r.especie.rotulo} · ${r.porte.rotulo} · ${r.cor}'),
                subtitle: Text(
                    '${r.bairro} · ${r.tutor.rotulo}'
                    '${r.castrado == Castrado.sim ? ' · Castrado' : ''}'
                    '\n${_formatarData(r.dataHora)}'),
                isThreeLine: true,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => DetalhesScreen(registro: r)),
                ),
                trailing: r.saude == EstadoSaude.ruim
                    ? Icon(Icons.healing,
                        color: Theme.of(context).colorScheme.error)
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
