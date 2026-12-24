import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../models/papel.dart';

/// Tela do administrador: aprovar voluntários e definir o perfil de cada um.
/// (Substitui a aprovação manual pelo console do Firebase.)
class VoluntariosScreen extends StatelessWidget {
  const VoluntariosScreen({
    super.key,
    required this.db,
    required this.usuarioAtual,
  });

  final FirebaseFirestore db;
  final String usuarioAtual;

  @override
  Widget build(BuildContext context) {
    final colecao = db.collection('voluntarios');
    return Scaffold(
      appBar: AppBar(title: const Text('Voluntários')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: colecao.snapshots(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Erro: ${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          // Pendentes primeiro, depois por e-mail.
          final docs = snap.data!.docs.toList()
            ..sort((a, b) {
              final pa = a.data()['aprovado'] == true ? 1 : 0;
              final pb = b.data()['aprovado'] == true ? 1 : 0;
              if (pa != pb) return pa.compareTo(pb);
              return '${a.data()['email']}'.compareTo('${b.data()['email']}');
            });

          return ListView.separated(
            itemCount: docs.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final doc = docs[i];
              final dados = doc.data();
              final aprovado = dados['aprovado'] == true;
              final papel = Papel.deNome(dados['papel']);
              final souEu = doc.id == usuarioAtual;

              return ListTile(
                leading: Icon(
                  aprovado ? Icons.verified_user : Icons.hourglass_top,
                  color: aprovado
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.error,
                ),
                title: Text(
                  '${dados['email'] ?? doc.id}${souEu ? ' (você)' : ''}',
                ),
                subtitle: Text(
                  aprovado ? papel.rotulo : 'Aguardando aprovação',
                ),
                trailing: souEu
                    ? null // ninguém muda o próprio acesso (evita se trancar fora)
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          DropdownButton<Papel>(
                            value: papel,
                            underline: const SizedBox.shrink(),
                            items: [
                              for (final p in Papel.values)
                                DropdownMenuItem(
                                  value: p,
                                  child: Text(p.rotulo),
                                ),
                            ],
                            onChanged: (p) =>
                                doc.reference.update({'papel': p!.name}),
                          ),
                          Switch(
                            value: aprovado,
                            onChanged: (v) =>
                                doc.reference.update({'aprovado': v}),
                          ),
                        ],
                      ),
              );
            },
          );
        },
      ),
    );
  }
}
