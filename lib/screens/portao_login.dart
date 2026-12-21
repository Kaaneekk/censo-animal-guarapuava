import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../data/registros_repository.dart';
import 'home_screen.dart';
import 'login_screen.dart';

/// "Portão" do app: sem login mostra a tela de entrada,
/// com login mostra o app. Troca sozinho quando o usuário entra ou sai.
class PortaoLogin extends StatelessWidget {
  const PortaoLogin({super.key, required this.auth, required this.db});

  final FirebaseAuth auth;
  final FirebaseFirestore db;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: auth.authStateChanges(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final usuario = snap.data;
        if (usuario == null) return LoginScreen(auth: auth);
        // A key pelo uid recria o repositório se outro usuário entrar.
        return _AppDoUsuario(key: ValueKey(usuario.uid), auth: auth, db: db);
      },
    );
  }
}

/// Cria o repositório só depois do login: as regras do Firestore
/// bloqueiam a leitura de quem não está logado.
class _AppDoUsuario extends StatefulWidget {
  const _AppDoUsuario({super.key, required this.auth, required this.db});

  final FirebaseAuth auth;
  final FirebaseFirestore db;

  @override
  State<_AppDoUsuario> createState() => _AppDoUsuarioState();
}

class _AppDoUsuarioState extends State<_AppDoUsuario> {
  late final RegistrosRepository _repo = RegistrosRepository(widget.db);

  @override
  void dispose() {
    _repo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HomeScreen(
      repo: _repo,
      usuarioAtual: widget.auth.currentUser?.uid ?? '',
      onSair: widget.auth.signOut,
    );
  }
}
