# Plano de sprints

Sprints de 2 semanas, de 07/12/2026 a 15/04/2027 (recesso de fim de ano não conta).
Carga do estágio: até 6 h por dia e 30 h por semana, total de 520 h.
As estimativas servem para planejar; as horas reais ficam no DIARIO.md e na ficha de frequência.

| Sprint | Período | Objetivo | Entregas |
|---|---|---|---|
| 0 | 07/12 – 20/12 | Base do projeto | Ambiente Flutter, repositório, protótipo das telas (inicial, cadastro, lista, detalhes), foto, filtros, perguntas de requisitos à comissão |
| — | Recesso | — | (datas a confirmar com o Campo Real) |
| 1 | 05/01 – 16/01 | Dados de verdade | Projeto no Firebase, Firestore no lugar da lista em memória, login dos voluntários, publicação do PWA no Firebase Hosting |
| 2 | 19/01 – 30/01 | Coleta em campo | GPS e bairro automático (mapa de bairros), funcionamento offline, fotos no Cloud Storage, Android Studio e teste em celular |
| 3 | 02/02 – 13/02 | Painel da comissão | Campos ajustados com as respostas da comissão, cores padronizadas, mapa com os registros, totais por bairro, exportação para planilha |
| 4 | 16/02 – 27/02 | IA – sugestões | Gemini (Firebase AI Logic) sugerindo espécie, porte e cor pela foto; avaliação com ~50 fotos reais (taxa de acerto) |
| 5 | 02/03 – 13/03 | IA – duplicatas e design | Alerta de animal possivelmente já registrado (foto + distância), identidade visual, tela de ajuda para voluntários |
| 6 | 16/03 – 27/03 | Piloto | Teste com voluntários em um bairro, coleta de feedback, correções |
| 7 | 30/03 – 15/04 | Entrega | Ajustes finais, relatório de dados para a comissão, documentação, relatório do estágio e apresentação |

## Riscos

- **Respostas da comissão** atrasarem: seguir com campos provisórios e ajustar depois.
- **Piloto** depender da agenda dos voluntários: combinar a data ainda em janeiro.
- **Detecção de duplicatas** ser imprecisa: plano B é mostrar ao voluntário os animais registrados por perto para ele decidir.
- **Contagem real** acontecer depois de abril: o relatório final cobre o piloto.
