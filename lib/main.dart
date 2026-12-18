import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'data/registros_repository.dart';
import 'firebase_options.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Guarda os dados no aparelho para funcionar sem internet.
  FirebaseFirestore.instance.settings =
      const Settings(persistenceEnabled: true);

  runApp(CensoAnimalApp(repo: RegistrosRepository(FirebaseFirestore.instance)));
}

class CensoAnimalApp extends StatelessWidget {
  const CensoAnimalApp({super.key, required this.repo});

  final RegistrosRepository repo;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Censo Animal Guarapuava',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)),
      ),
      home: HomeScreen(repo: repo),
    );
  }
}
