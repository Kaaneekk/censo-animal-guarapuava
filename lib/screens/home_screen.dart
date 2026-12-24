import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../data/registros_repository.dart';
import '../models/papel.dart';
import '../models/registro_animal.dart';
import 'cadastro_screen.dart';
import 'lista_screen.dart';
import 'mapa_screen.dart';
import 'painel_screen.dart';
import 'voluntarios_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.repo,
    required this.usuarioAtual,
    this.papel = Papel.voluntario,
    this.db,
    this.onSair,
  });

  final RegistrosRepository repo;
  final String usuarioAtual;

  /// Perfil de acesso: define quais botões aparecem.
  final Papel papel;

  /// Banco (para a tela de voluntários do administrador).
  final FirebaseFirestore? db;

  /// Ação do botão "Sair" (logout).
  final VoidCallback? onSair;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Censo Animal Guarapuava'),
        actions: [
          if (papel.gerenciaVoluntarios && db != null)
            IconButton(
              tooltip: 'Voluntários',
              icon: const Icon(Icons.group),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      VoluntariosScreen(db: db!, usuarioAtual: usuarioAtual),
                ),
              ),
            ),
          if (papel.vePainel)
            IconButton(
              tooltip: 'Mapa do censo',
              icon: const Icon(Icons.map_outlined),
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => MapaScreen(repo: repo))),
            ),
          if (papel.vePainel)
            IconButton(
              tooltip: 'Painel da Comissão',
              icon: const Icon(Icons.insights),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => PainelScreen(repo: repo)),
              ),
            ),
          if (onSair != null)
            IconButton(
              tooltip: 'Sair',
              icon: const Icon(Icons.logout),
              onPressed: onSair,
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                CadastroScreen(repo: repo, usuarioAtual: usuarioAtual),
          ),
        ),
        icon: const Icon(Icons.add_a_photo),
        label: const Text('Cadastrar animal'),
      ),
      body: ListenableBuilder(
        listenable: repo,
        builder: (context, _) {
          final bairros = repo.totaisPorBairro;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              Card(
                color: cores.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        '${repo.total}',
                        style: Theme.of(context).textTheme.displayMedium,
                      ),
                      const Text('animais registrados'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _Contador(
                    rotulo: 'Cães',
                    valor: repo.contarEspecie(Especie.cao),
                    icone: const FaIcon(FontAwesomeIcons.dog, size: 22),
                    onTap: () => _abrirLista(
                      context,
                      'Cães',
                      (r) => r.especie == Especie.cao,
                    ),
                  ),
                  _Contador(
                    rotulo: 'Gatos',
                    valor: repo.contarEspecie(Especie.gato),
                    icone: const FaIcon(FontAwesomeIcons.cat, size: 22),
                    onTap: () => _abrirLista(
                      context,
                      'Gatos',
                      (r) => r.especie == Especie.gato,
                    ),
                  ),
                  _Contador(
                    rotulo: 'Vulneráveis',
                    valor: repo.contar((r) => r.situacao.vulneravel),
                    icone: const Icon(Icons.warning_amber_rounded),
                    onTap: () => _abrirLista(
                      context,
                      'Sem tutor ou abandonados',
                      (r) => r.situacao.vulneravel,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Por bairro',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              for (final b in bairros)
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.location_on_outlined),
                  title: Text(b.key),
                  onTap: () =>
                      _abrirLista(context, b.key, (r) => r.bairro == b.key),
                  trailing: Text(
                    '${b.value}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ListaScreen(repo: repo)),
                ),
                icon: const Icon(Icons.list),
                label: const Text('Ver todos os registros'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _abrirLista(
    BuildContext context,
    String titulo,
    bool Function(RegistroAnimal) filtro,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ListaScreen(repo: repo, titulo: titulo, filtro: filtro),
      ),
    );
  }
}

class _Contador extends StatelessWidget {
  const _Contador({
    required this.rotulo,
    required this.valor,
    required this.icone,
    required this.onTap,
  });

  final String rotulo;
  final int valor;
  final Widget icone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                icone,
                const SizedBox(height: 4),
                Text('$valor', style: Theme.of(context).textTheme.titleLarge),
                Text(rotulo),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
