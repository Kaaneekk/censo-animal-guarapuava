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

## 18/12/2026 (16h38–22h15, pausa de ~1h)
- Lembrete enviado ao prof. Helton (ainda sem resposta).
- Projeto criado no Firebase (`censo-animal-guarapuava`, plano Spark).
- Cloud Firestore criado: edição Standard, região southamerica-east1 (São Paulo), modo de teste.
  - **Pendência:** o modo de teste expira em 30 dias; escrever as regras de segurança com login na sprint 1.
- Firebase CLI e FlutterFire CLI instalados; bloqueio de scripts do PowerShell contornado com `firebase.cmd`.
- `flutterfire configure`: apps Android e web registrados, `lib/firebase_options.dart` gerado.
- Repositório trocado da lista em memória para o Firestore (coleção `registros`), com persistência offline.
- `toMap`/`fromMap` no modelo (enums salvos pelo nome); foto provisoriamente no documento (até a sprint 2).
- Testes passaram a usar um Firestore falso (`fake_cloud_firestore`).
- Teste: dados conferidos no console do Firestore (coleção `registros`, enums pelo nome, data e foto).
- Achado de usabilidade: ao salvar sem bairro, o aviso ficava no topo, fora da tela. Agora aparece a mensagem "Preencha os campos em vermelho" e a tela rola até o campo.
- Cadastro lembra o último bairro usado (voluntário registra vários animais seguidos no mesmo bairro).
- Campo opcional "Nome ou apelido (se souber)": ajuda a identificar animais comunitários e evitar contagem dupla.
- Publicação do PWA no Firebase Hosting: https://censo-animal-guarapuava.web.app (`flutter build web --release` + `firebase deploy --only hosting`).
- Nome do app instalado, descrição e cor do tema ajustados (`web/manifest.json` e `web/index.html`).
  - **Atenção:** com o Firestore em modo de teste, quem tiver o link consegue gravar. Login e regras antes de passar o link aos voluntários.
- Teste no celular: app instalado pela tela inicial, cadastro com foto pela câmera e registro aparecendo também no PC (mesmo banco). Tudo funcionando.

## 21/12/2026 (16h33–20h30, pausa de ~22 min)
- Login por e-mail/senha ativado no Firebase Authentication.
- Tela de login (entrar, criar conta, esqueci a senha) com mensagens de erro em português.
- "Portão" de login: sem login mostra a tela de entrada; com login mostra o app. Botão "Sair" na tela inicial.
- Cada registro guarda quem cadastrou (`criadoPor`, uid do voluntário).
- Regras de segurança do Firestore (`firestore.rules`) no lugar do modo de teste: só logados leem e cadastram, o registro precisa estar no nome de quem cadastra, ninguém edita/apaga pelo app.
- Achado no teste do login: faltava conferir a senha. Botão de mostrar/esconder senha e campo "Confirmar senha" no modo de criar conta (entrar e criar conta viraram dois modos da mesma tela).
- Aprovação de voluntários: na primeira entrada o app cria `voluntarios/{uid}` com `aprovado: false` e mostra "Aguardando aprovação"; quando a comissão marca `aprovado: true` (pelo console, por enquanto), o app libera sozinho.
- Regras atualizadas: só voluntários aprovados leem e cadastram registros; ninguém consegue se aprovar sozinho.
- Teste da aprovação: conta nova caiu em "Aguardando aprovação"; ao marcar `aprovado: true` no console, o app liberou na hora. Regras publicadas e nova versão no Hosting.
- Resposta do prof. Helton (sáb., 19/12): repassou as perguntas à comissão, que vai discuti-las na última reunião do ano (segunda, 21/12, à tarde) e depois ele repassa as respostas.

## 22/12/2026 (16h33–23h05, pausa de ~30 min para jantar)
- Documento da Comissão (`docs/CENSO ANIMAL.pdf`) recebido e analisado; comparação com o app em `docs/requisitos-comissao.md`.
- Cadastro ajustado aos pedidos da Comissão: idade aproximada, raça (vazio = SRD), vacinação, saúde com marcadores (ferimentos, doença, desnutrição), **situação do animal** com 6 opções (com tutor, comunitário, sem tutor, abandono, acolhido por ONG/protetor, lar temporário) e **fonte da informação** (confirmada, observada, relatada).
- Tela inicial: card "Vulneráveis" (sem tutor + abandono) no lugar de "Sem tutor".
- Leitura tolerante de registros antigos (campos novos ganham valor padrão) e testes para isso.
- (19h40) Início do GPS (sprint 2 adiantada).
- GPS no cadastro (`geolocator`): busca a localização ao abrir o cadastro, mostra a precisão e permite tentar de novo; se falhar, o registro pode ser salvo sem localização.
- Localização salva no Firestore como `GeoPoint` (campo `local`) + `precisao`.
- Mapa (OpenStreetMap, `flutter_map`) nos detalhes, com o ponto onde o animal foi visto.
- Permissões de localização no Android.
- Problema encontrado: celular continuava com a versão antiga do app. Causa: o Firebase Hosting guarda os arquivos em cache por 1 hora. Solução: cabeçalho `Cache-Control: no-cache` para HTML/JS/JSON no `firebase.json` (o navegador sempre confere se há versão nova).
- Teste no celular: GPS funcionando (precisão baixa dentro de casa; testar ao ar livre). Ideia: guardar a melhor leitura do GPS por alguns segundos em vez da primeira.

## 23/12/2026 (16h29–22h40, sem pausa)
- Bairros oficiais: Malha de Bairros do IBGE (Censo 2022, arquivo do PR). Recortados os 26 bairros de Guarapuava, contornos simplificados e salvos em `assets/bairros_guarapuava.geojson` (57 KB). Arquivo original em `dados_brutos/` (fora do Git).
- Bairro automático pelo GPS: o app confere em qual contorno o ponto caiu (algoritmo do "raio"), sem internet. Se cair fora, marca "Fora da área urbana (distrito/rural)". O voluntário confere e pode trocar.
- A lista de bairros do cadastro passou a ser a oficial (no lugar dos 10 de exemplo).
- Teste automático com endereços conhecidos (Boqueirão, Morro Alto e área rural).
- Painel da Comissão (ícone de gráfico na tela inicial): visão geral, castração (%), situação dos animais (vulneráveis em destaque), saúde e vacinação, e tabela por bairro (total, não castrados, vulneráveis, comunitários, precisam de atendimento).
- Cálculos separados da tela (`lib/data/indicadores.dart`) e testados.
- Mapa do censo (ícone de mapa na tela inicial): contornos dos 26 bairros oficiais pintados de vermelho conforme a quantidade de animais do filtro; um ponto por animal com a cor da situação (legenda); filtros: todos, vulneráveis, precisam de atendimento, não castrados; tocar no ponto abre os detalhes. É o "mapa de vulnerabilidade" pedido pela Comissão (item 3).
- Exportação para planilha: botão de download no painel gera um CSV (separador ";" e BOM UTF-8 para abrir certo no Excel em português). Foto e id do voluntário ficam fora da planilha (proteção de dados).
- Download no navegador com `package:web` e importação condicional (`lib/plataforma/`), para não quebrar o Android nativo.
- Perfis de acesso (pedido da Comissão): voluntário (cadastra), coordenador (também vê painel e mapa) e administrador (também aprova voluntários e define perfis). Campo `papel` em `voluntarios/{uid}`.
- Tela "Voluntários" para o administrador: pendentes primeiro, interruptor de aprovação e escolha do perfil. Ninguém altera o próprio acesso.
- Regras do Firestore atualizadas: só o administrador lê todos os cadastros e altera apenas `aprovado` e `papel`; ninguém cria o próprio cadastro já com perfil.

## 28/12/2026 (17h37–22h35, pausa de ~1h para jantar) — recesso: confirmar com o prof. Giovane se conta
- Prof. Helton e Elci (comissão) aprovados como coordenadores pelo app (24/12). Retorno do prof. Helton: "Cara, como ficou bom o app. Parabéns pelo seu trabalho".
- Corrigir e apagar registros (coordenadores e administradores): botões nos detalhes; a correção reaproveita a tela de cadastro já preenchida, mantém data, autor e localização originais e registra quem corrigiu e quando (`editadoPor`, `editadoEm`). Apagar pede confirmação.
- Detalhes passaram a acompanhar o repositório (mostram a versão corrigida na hora).
- Regras do Firestore: update/delete só para coordenador ou administrador; o autor do registro não pode ser trocado.
- Bug no teste: correção não salvava. Causa provável: registros antigos (de antes do login) não têm o campo `criadoPor`, e a regra comparava esse campo. Regra ajustada com `get('criadoPor', '')`. Correção e exclusão agora avisam na tela se o servidor recusar (antes falhavam sem aviso).
- Aviso de privacidade (LGPD) no primeiro acesso: o que o app registra, o que não registra (dados de tutores), quem usa os dados e segurança. O aceite fica salvo no cadastro do voluntário (`privacidadeAceitaEm`); regra permite ao próprio voluntário gravar só esse campo.
