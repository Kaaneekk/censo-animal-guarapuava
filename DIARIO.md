# Diário do estágio

Anotar ao fim de cada dia: o que foi feito, decisões tomadas, problemas e próximos passos.
Serve de base para a ficha de frequência e para o relatório final.
No título de cada dia vai o horário de início e fim do trabalho.

## 10/12/2026 (19h30–22h40)
- Definição da tecnologia: Flutter (Android + PWA) com Firebase.
- Criação da pasta do projeto, README e cronograma.
- Levantamento das perguntas de requisitos para o prof. Helton (docs/requisitos.md).
- Instalação do Flutter SDK (3.50.3, canal stable) em C:\src\flutter e configuração do PATH.
- Correção do erro "dubious ownership" do Git (SDK baixado como administrador) com safe.directory.
- `flutter doctor`: Flutter e Chrome ok; Android toolchain fica para janeiro.
- Criação do projeto Flutter (`censo_animal`, plataformas Android e web) e teste no Chrome.
- Criação do repositório público no GitHub (Kaaneekk/censo-animal-guarapuava) e primeiro push.

**Próximos passos:** enviar as perguntas de requisitos ao prof. Helton; montar a estrutura de pastas e o protótipo das telas.

## 14/12/2026 (19h00–22h40)
- Protótipo das telas com dados de exemplo (ainda sem banco de dados):
  - Tela inicial: total de animais, cães, gatos, sem tutor e totais por bairro.
  - Cadastro: bairro, espécie, porte, sexo, cor, tutor, saúde e observações, com validação.
  - Lista de registros, do mais recente para o mais antigo.
- Organização do código em `models/` (dados do animal), `data/` (repositório em memória) e `screens/` (telas).
- Testes automáticos da tela inicial e do repositório (`flutter test`).
- Validação do protótipo: `flutter analyze` sem problemas, 2 testes passando e app rodando no Chrome.
- Novo campo **Castrado?** (Sim / Não / Não sei) no modelo, no cadastro e na lista; exemplos e teste atualizados.

**Próximos passos:** ajustar os campos com as respostas do prof. Helton; foto pela câmera e GPS.

## 16/12/2026 (18h40–22h15)
- Envio das perguntas de requisitos ao prof. Helton (aguardando resposta).
- Tela de detalhes do registro: ao tocar num animal da lista, mostra todos os dados.

## 17/12/2026 (16h35–22h30, pausa de ~1h30)
- Foto do animal no cadastro (câmera/galeria com `image_picker`), na lista e nos detalhes; foto reduzida antes de salvar.
- Teste em modo celular (DevTools): foto com `BoxFit.contain` para mostrar o animal inteiro.
- Achado de usabilidade no teste: os cards da tela inicial pareciam clicáveis. Cards de Cães, Gatos e Sem tutor e a lista de bairros agora abrem a lista filtrada.
- Melhoria identificada: trocar o campo de cor por uma lista padronizada (cada voluntário escreve de um jeito).
- Ícones de cão e gato com Font Awesome (o Material Icons não tem gato); ajuste de tipo `FaIconData` da versão nova da biblioteca.
- Plano de sprints até abril (docs/sprints.md).
- Leitura do código (~30 min) e estudo do Firestore para a sprint 1 (~30 min).
- Cor/pelagem virou lista fixa (`enum Cor`: caramelo, preto, branco, marrom, cinza, bege, rajado, malhado, outra), com validação no cadastro.
