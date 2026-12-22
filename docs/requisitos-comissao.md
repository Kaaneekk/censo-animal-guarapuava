# Requisitos da Comissão (documento "CENSO ANIMAL.pdf", recebido em 22/12/2026)

Enviado pelo prof. Helton Felipe Stremel após a reunião da Comissão de 21/12/2026.
Original em `docs/CENSO ANIMAL.pdf`.

**Visão da comissão:** não só um cadastro, mas um *Censo Municipal da População Animal*:
saber onde estão os animais, em que condições vivem, se têm responsáveis, quais estão
vulneráveis e quais regiões precisam de mais atenção do poder público.

## Comparação com o app atual

Legenda: ✅ já tem · 🟡 parcial · ❌ falta

### 1. Cadastro

| Pedido da comissão | Situação | O que fazer |
|---|---|---|
| Fotografia | ✅ | — |
| Espécie (cão/gato) | ✅ | — |
| Sexo | ✅ | — |
| Porte | ✅ | — |
| Idade aproximada | ❌ | Filhote / jovem / adulto / idoso / não sei |
| Cor predominante | ✅ | Lista padronizada já existe |
| Raça quando identificável, ou SRD | ❌ | SRD por padrão + raça opcional (IA pode sugerir) |
| Castração | ✅ | — |
| Situação vacinal, quando conhecida | ❌ | Vacinado / não vacinado / não sei |
| Condições aparentes de saúde | 🟡 | Hoje: bom/regular/ruim |
| Ferimentos, doenças, desnutrição | ❌ | Marcadores separados (pode marcar mais de um) |
| Localização geográfica e bairro | 🟡 | Bairro manual; falta GPS (sprint 2) |
| Data e voluntário responsável | ✅ | Data e uid do voluntário já são salvos |

### 2. Situação do animal (ponto mais importante para a comissão)

| Pedido | Situação |
|---|---|
| Com tutor identificado | 🟡 (hoje "tem tutor, mas fica solto") |
| Comunitário | ❌ |
| Sem tutor identificado | 🟡 (hoje "sem tutor") |
| Em situação de abandono | ❌ |
| Acolhido por ONG ou protetor independente | ❌ |
| Em lar temporário | ❌ |
| **Fonte da informação:** confirmada, observada ou relatada por terceiros | ❌ |

> "Não podemos confundir um animal que circula livremente com um animal abandonado."

### 3. Áreas de vulnerabilidade (mapa)

❌ Mapa de Guarapuava com bairros (e divisões menores, se possível), mostrando:
concentração de animais de rua, abandono, demanda por castração, não castrados,
necessidade de atendimento veterinário e locais com animais comunitários/cuidadores.

### 4. Painel de indicadores para a comissão

| Indicador | Situação |
|---|---|
| Total de cães e gatos | ✅ |
| Quantidade por bairro | ✅ |
| % castrados e não castrados | ❌ |
| Com tutor e sem tutor | 🟡 |
| Animais comunitários | ❌ |
| Animais em vulnerabilidade | ❌ |
| Distribuição territorial (mapa) | ❌ |

### 5. Funcionamento

| Pedido | Situação |
|---|---|
| Android e iPhone | 🟡 PWA funciona nos dois; testar no iPhone |
| Registro por fotografia | ✅ |
| Geolocalização automática | ❌ (sprint 2) |
| Funciona sem internet | ✅ (Firestore offline) |
| Identificar cadastros duplicados | ❌ (sprint 5) |
| Perfis: voluntário, coordenador, administrador | 🟡 hoje só "aprovado ou não" |
| Proteção de dados pessoais dos tutores (LGPD) | 🟡 não coletamos dados de tutores; manter assim |
| Exportar relatórios e estatísticas | ❌ (sprint 3) |

## Perguntas que ainda ficaram em aberto

- Existe mapa oficial dos bairros (arquivo/shape) com a Prefeitura?
- Quantos voluntários e quais celulares?
- Quando será a contagem e se dá para fazer um piloto em março.
- Quem serão os coordenadores e administradores.
- Precisa registrar dados de tutores (nome/telefone)? Se não, melhor não coletar (LGPD).
