import 'package:flutter_test/flutter_test.dart';

import 'package:censo_animal/data/registros_repository.dart';
import 'package:censo_animal/main.dart';
import 'package:censo_animal/models/registro_animal.dart';

void main() {
  testWidgets('Tela inicial mostra o total e o botão de cadastro', (
    tester,
  ) async {
    final repo = RegistrosRepository();
    await tester.pumpWidget(CensoAnimalApp(repo: repo));

    expect(find.text('${repo.total}'), findsOneWidget);
    expect(find.text('Cadastrar animal'), findsOneWidget);
  });

  test('Adicionar registro aumenta o total e conta por bairro', () {
    final repo = RegistrosRepository();
    final antes = repo.total;

    repo.adicionar(
      RegistroAnimal(
        id: 'teste',
        especie: Especie.gato,
        porte: Porte.pequeno,
        sexo: Sexo.femea,
        castrado: Castrado.sim,
        cor: Cor.preto,
        saude: EstadoSaude.bom,
        tutor: SituacaoTutor.semTutor,
        bairro: 'Trianon',
        dataHora: DateTime(2026, 12, 14),
      ),
    );

    expect(repo.total, antes + 1);
    expect(repo.registros.first.id, 'teste');
    expect(repo.totaisPorBairro.any((b) => b.key == 'Trianon'), isTrue);
  });
}
