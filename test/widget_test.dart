import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:censo_animal/data/registros_repository.dart';
import 'package:censo_animal/main.dart';
import 'package:censo_animal/screens/home_screen.dart';
import 'package:censo_animal/models/registro_animal.dart';

RegistroAnimal _gato(String id) => RegistroAnimal(
      id: id,
      especie: Especie.gato,
      porte: Porte.pequeno,
      sexo: Sexo.femea,
      castrado: Castrado.sim,
      cor: Cor.preto,
      saude: EstadoSaude.bom,
      tutor: SituacaoTutor.semTutor,
      bairro: 'Trianon',
      dataHora: DateTime(2026, 12, 18),
      nome: 'Frajola',
      criadoPor: 'voluntario-1',
    );

void main() {
  // Os testes usam um Firestore falso, em memória, sem internet.

  testWidgets('Tela inicial mostra o total e o botão de cadastro',
      (tester) async {
    final repo = RegistrosRepository(FakeFirebaseFirestore());
    await tester.pumpWidget(
      CensoAnimalApp(home: HomeScreen(repo: repo, usuarioAtual: 'teste')),
    );
    await tester.pump();

    expect(find.text('animais registrados'), findsOneWidget);
    expect(find.text('Cadastrar animal'), findsOneWidget);
  });

  test('Adicionar registro salva no banco e conta por bairro', () async {
    final db = FakeFirebaseFirestore();
    final repo = RegistrosRepository(db);

    repo.adicionar(_gato('teste'));
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(repo.total, 1);
    expect(repo.registros.first.id, 'teste');
    expect(repo.totaisPorBairro.single.key, 'Trianon');

    // Confere que o documento foi gravado com os nomes dos enums.
    final doc = await db.collection('registros').doc('teste').get();
    expect(doc.data()!['especie'], 'gato');
  });

  test('toMap e fromMap devolvem o mesmo registro', () {
    final original = _gato('x');
    final copia = RegistroAnimal.fromMap('x', original.toMap());
    expect(copia.especie, original.especie);
    expect(copia.cor, original.cor);
    expect(copia.dataHora, original.dataHora);
    expect(copia.nome, 'Frajola');
    expect(copia.criadoPor, 'voluntario-1');
  });
}
