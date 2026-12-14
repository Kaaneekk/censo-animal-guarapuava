import 'package:material_ui/material_ui.dart';

import 'data/registros_repository.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(CensoAnimalApp(repo: RegistrosRepository()));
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
