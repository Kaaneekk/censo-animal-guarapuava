import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:censo_animal/data/bairros.dart';
import 'package:censo_animal/data/exportar_csv.dart';
import 'package:censo_animal/data/indicadores.dart';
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
      situacao: SituacaoAnimal.comunitario,
      fonte: FonteInformacao.relatada,
      idade: Idade.adulto,
      desnutricao: true,
      bairro: 'Trianon',
      dataHora: DateTime(2026, 12, 18),
      nome: 'Frajola',
      criadoPor: 'voluntario-1',
      latitude: -25.3935,
      longitude: -51.4562,
      precisao: 12,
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
    expect(copia.situacao, SituacaoAnimal.comunitario);
    expect(copia.fonte, FonteInformacao.relatada);
    expect(copia.idade, Idade.adulto);
    expect(copia.desnutricao, isTrue);
    expect(copia.racaRotulo, 'SRD');
    expect(copia.latitude, -25.3935);
    expect(copia.longitude, -51.4562);
  });

  test('Registro antigo (sem campos novos) é lido com valores padrão', () {
    final antigo = {
      'especie': 'cao',
      'porte': 'medio',
      'sexo': 'macho',
      'castrado': 'sim',
      'cor': 'caramelo',
      'saude': 'bom',
      'tutor': 'comTutor', // campo antigo, não existe mais
      'bairro': 'Centro',
      'dataHora': Timestamp.fromDate(DateTime(2026, 12, 18)),
    };
    final r = RegistroAnimal.fromMap('velho', antigo);
    expect(r.situacao, SituacaoAnimal.semTutor);
    expect(r.idade, Idade.naoSei);
    expect(r.vacinacao, Vacinacao.naoSei);
  });

  test('Bairro pelo GPS com o arquivo oficial do IBGE', () {
    final bairros = Bairros.deGeoJson(
      File('assets/bairros_guarapuava.geojson').readAsStringSync(),
    );
    expect(bairros.nomes.length, 26);
    // Endereços conhecidos (coordenadas do OpenStreetMap).
    expect(bairros.encontrar(-25.4083932, -51.4799138), 'Boqueirão');
    expect(bairros.encontrar(-25.3829772, -51.4434651), 'Morro Alto');
    // Área rural, fora dos bairros.
    expect(bairros.encontrar(-25.55, -51.48), isNull);
  });

  test('Indicadores do painel: percentuais e resumo por bairro', () {
    RegistroAnimal r(String bairro, Castrado c, SituacaoAnimal s,
            {bool ferido = false}) =>
        RegistroAnimal(
          id: bairro + c.name + s.name,
          especie: Especie.cao,
          porte: Porte.medio,
          sexo: Sexo.macho,
          castrado: c,
          cor: Cor.caramelo,
          saude: EstadoSaude.bom,
          ferimentos: ferido,
          situacao: s,
          bairro: bairro,
          dataHora: DateTime(2026, 12, 23),
        );

    final ind = Indicadores.de([
      r('Centro', Castrado.sim, SituacaoAnimal.comunitario),
      r('Centro', Castrado.nao, SituacaoAnimal.abandono, ferido: true),
      r('Centro', Castrado.naoSei, SituacaoAnimal.semTutor),
      r('Batel', Castrado.nao, SituacaoAnimal.comTutor),
    ]);

    expect(ind.total, 4);
    expect(ind.castrados, 1);
    expect(ind.naoCastrados, 2);
    expect(ind.castracaoDesconhecida, 1);
    expect(ind.pct(ind.naoCastrados), 50);
    expect(ind.vulneraveis, 2); // abandono + sem tutor
    expect(ind.precisamAtendimento, 1);
    expect(ind.porBairro.first.bairro, 'Centro');
    expect(ind.porBairro.first.total, 3);
    expect(ind.porBairro.first.comunitarios, 1);
  });

  test('Planilha CSV: cabeçalho, separador e textos com ponto e vírgula', () {
    final csv = gerarCsv([
      RegistroAnimal(
        id: 'a',
        especie: Especie.gato,
        porte: Porte.pequeno,
        sexo: Sexo.femea,
        castrado: Castrado.sim,
        cor: Cor.preto,
        saude: EstadoSaude.bom,
        situacao: SituacaoAnimal.comunitario,
        bairro: 'Centro',
        dataHora: DateTime(2026, 12, 23, 20, 5),
        observacao: 'Fica na praça; come no bar',
      ),
    ]);
    final linhas = csv.trim().split('\r\n');
    expect(csv.startsWith('\uFEFF'), isTrue);
    expect(linhas.length, 2);
    expect(linhas[0], contains('Situação;Fonte da informação'));
    expect(linhas[1], startsWith('23/12/2026 20:05;Centro;Comunitário'));
    expect(linhas[1], contains('"Fica na praça; come no bar"'));
  });
}
