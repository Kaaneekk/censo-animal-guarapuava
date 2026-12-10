# Censo Animal Guarapuava

App para o censo de animais em situação de rua em Guarapuava (PR), em apoio à
Comissão Especial para a Proteção Animal do município.

Projeto do Estágio Supervisionado de Engenharia de Software – Centro Universitário Campo Real.

- **Estagiário:** Luiz Gustavo Burei
- **Supervisor:** prof. Giovane Galvão
- **Demanda:** prof. Helton Felipe Stremel (Medicina Veterinária)
- **Período:** 07/12/2026 a 15/04/2027

## O problema

Não se sabe quantos animais vivem na rua em cada bairro, nem quantos têm tutor
mas circulam soltos. Sem esse número, a comissão não consegue planejar ações
nem distribuir recursos.

## O que o app faz

- **Coleta (celular):** o voluntário registra o animal com foto, localização GPS
  (bairro automático), espécie, porte, sexo, pelagem, estado de saúde e se tem tutor.
  Funciona sem internet e envia quando a conexão volta.
- **Evitar contagem dupla:** alerta quando um animal parecido já foi registrado por perto.
- **IA:** sugere espécie, porte e pelagem a partir da foto (o voluntário confirma).
- **Painel web:** mapa e totais por bairro, com exportação para planilha.

## Tecnologias

- Flutter (Android + web/PWA)
- Firebase: Authentication, Cloud Firestore (offline), Cloud Storage, Hosting

## Cronograma

| Período | Entrega |
|---|---|
| Dez | Requisitos com a comissão, estrutura do projeto, protótipo de telas |
| Jan | App de coleta: foto, GPS, bairro automático, offline, login |
| Fev | Painel web: mapa, totais por bairro, exportação |
| Fev–Mar | IA: espécie/porte/pelagem, alerta de duplicata |
| Mar | Piloto com voluntários em um bairro |
| Abr | Ajustes, relatório e apresentação |

Registro diário do trabalho em [DIARIO.md](DIARIO.md).
