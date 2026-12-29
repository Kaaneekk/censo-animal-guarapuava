import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../data/registros_repository.dart';
import '../models/papel.dart';
import 'aguardando_screen.dart';
import 'home_screen.dart';
import 'login_screen.dart';
import 'privacidade_screen.dart';

/// "Portão" do app, em duas etapas:
/// 1. sem login → tela de entrada;
/// 2. com login, mas não aprovado pela comissão → "Aguardando aprovação";
/// 3. aprovado → app.
/// Tudo troca sozinho quando o login ou a aprovação mudam.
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
          return const _Carregando();
        }
        final usuario = snap.data;
        if (usuario == null) return LoginScreen(auth: auth);
        return _VerificaAprovacao(
          key: ValueKey(usuario.uid),
          usuario: usuario,
          auth: auth,
          db: db,
        );
      },
    );
  }
}

/// Garante que o voluntário tem um documento em `voluntarios/{uid}`
/// e acompanha o campo `aprovado`.
class _VerificaAprovacao extends StatefulWidget {
  const _VerificaAprovacao({
    super.key,
    required this.usuario,
    required this.auth,
    required this.db,
  });

  final User usuario;
  final FirebaseAuth auth;
  final FirebaseFirestore db;

  @override
  State<_VerificaAprovacao> createState() => _VerificaAprovacaoState();
}

class _VerificaAprovacaoState extends State<_VerificaAprovacao> {
  late final DocumentReference<Map<String, dynamic>> _doc = widget.db
      .collection('voluntarios')
      .doc(widget.usuario.uid);

  @override
  void initState() {
    super.initState();
    _garantirCadastro();
  }

  /// Cria o documento do voluntário na primeira vez (sempre não aprovado).
  Future<void> _garantirCadastro() async {
    final atual = await _doc.get();
    if (!atual.exists) {
      await _doc.set({
        'email': widget.usuario.email,
        'aprovado': false,
        'criadoEm': FieldValue.serverTimestamp(),
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _doc.snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) return const _Carregando();
        final dados = snap.data!.data();
        if (dados == null) return const _Carregando(); // criando o cadastro

        // 1º acesso: aviso de privacidade (LGPD). O aceite fica registrado.
        if (dados['privacidadeAceitaEm'] == null) {
          return PrivacidadeScreen(
            onAceitar: () => _doc.update({
              'privacidadeAceitaEm': FieldValue.serverTimestamp(),
            }),
            onSair: widget.auth.signOut,
          );
        }

        final aprovado = dados['aprovado'] == true;
        if (!aprovado) {
          return AguardandoScreen(
            email: widget.usuario.email ?? '',
            onSair: widget.auth.signOut,
          );
        }
        return _AppDoUsuario(
          uid: widget.usuario.uid,
          papel: Papel.deNome(snap.data!.data()?['papel']),
          auth: widget.auth,
          db: widget.db,
        );
      },
    );
  }
}

/// Cria o repositório só depois da aprovação: as regras do Firestore
/// bloqueiam a leitura dos registros por quem não foi aprovado.
class _AppDoUsuario extends StatefulWidget {
  const _AppDoUsuario({
    required this.uid,
    required this.papel,
    required this.auth,
    required this.db,
  });

  final String uid;
  final Papel papel;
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
    _repo
      ..usuarioAtual = widget.uid
      ..papel = widget.papel;
    return HomeScreen(
      repo: _repo,
      usuarioAtual: widget.uid,
      papel: widget.papel,
      db: widget.db,
      onSair: widget.auth.signOut,
    );
  }
}

class _Carregando extends StatelessWidget {
  const _Carregando();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}
