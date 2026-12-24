import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'data/bairros.dart';
import 'firebase_options.dart';
import 'screens/portao_login.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Bairros oficiais (vão dentro do app, funcionam sem internet).
  await Bairros.carregar();

  // Guarda os dados no aparelho para funcionar sem internet.
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
  );

  runApp(
    CensoAnimalApp(
      home: PortaoLogin(
        auth: FirebaseAuth.instance,
        db: FirebaseFirestore.instance,
      ),
    ),
  );
}

/// Tema e configuração geral. A tela inicial vem de fora
/// (no app é o portão de login; nos testes, a tela direto).
class CensoAnimalApp extends StatelessWidget {
  const CensoAnimalApp({super.key, required this.home});

  final Widget home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Censo Animal Guarapuava',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)),
      ),
      home: home,
    );
  }
}
