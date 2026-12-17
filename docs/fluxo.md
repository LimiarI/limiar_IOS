# Fluxo do app (versão 1)

## Navegação
5 abas: **Início**, **Planos**, **Diário**, **Bons hábitos**, **Ajustes**. Atalhos do Início: Respirar, Motivos, Anotar. Do Diário abre o Calendário; de Bons hábitos, Editar lista. Conexões entre dados e telas em `conexoes.md`. O SOS abre em tela cheia por cima e sempre volta ao Início.

```mermaid
flowchart TD
  L[Bloqueio Face ID, se ligado] --> I
  A[Boas-vindas] --> B[Hábitos] --> C[Motivos] --> D[Momentos] --> P[Início parado]
  P -->|Começar| I[Início]
  I -->|SOS| S1[1 Respirar] --> S2[2 Surfar] --> S3[3 Lembrar] --> S4[4 Escolher]
  S1 & S2 & S3 -->|Estou melhor| V[Vitória]
  S4 -->|Estou melhor| V
  S4 -->|Ainda forte| M[Mais 5 min] --> S2
  S4 -->|Recaí| R
  I -->|Recaí| R[Confirmar recaída]
  R -->|Cancelar| I
  R -->|Recomeçar| G[Registro]
  V -->|Anotar| G
  V -->|Concluir| I
  G -->|Salvar ou pular| I
  I -->|Números| H[Progresso]
  I --> Di[Diário] --> Pa[Padrões] --> N[Novo plano] --> Pl[Planos]
  I --> Pl --> N
  I --> Aj[Ajustes] --> Aju[Ajuda agora]
  Aj --> Del[Apagar dados] --> A
```

## Regras de ligação
| Regra | Motivo |
| --- | --- |
| "Estou melhor" em todos os passos do SOS | Saída sempre visível |
| Fechar o SOS (X) volta ao Início sem registrar | Sem cobrança |
| Recaída pede confirmação e permite desfazer | Evita zerar por engano |
| Registro pode ser pulado | Menos atrito |
| Recaída recomeça a contagem na hora | Sem esperar a meia-noite |
| Desfazer restaura a sequência anterior | Honestidade sem punição |
| Voltar e Salvar retornam à tela de origem (Ajuda, Registro) | Sem desvios |

## Ofensiva e metas
- Ofensiva: dias seguidos usando o app (uma ação no dia basta). Separada do contador "Livre há": recaída não zera a ofensiva.
- Dias de folga usados sozinhos; 3 missões curtas por dia; prêmios em 7, 14, 30 dias.
- Nunca avisar "você perdeu". Sem pressa, contagem regressiva ou cobrança.
- Metas curtas: 1 h, 6 h, 12 h, 1 a 7 dias, 10, 14, 21, 30. O anel mostra o tempo que falta para a próxima.

## Coisas boas
Lista de sugestões e itens próprios do dia. Serve de contraprova (TCC) ao "só faço coisas ruins": aparece no Início e na tela de recaída.

## Estados
- Contador: parado, contando, recém-reiniciado (com desfazer).
- Diário: vazio, com registros, com padrão (a partir de 3 registros).
- Cada hábito tem contador, recorde, total, registros e planos próprios.

## Base de UX
Uma ação principal por tela; ações no alcance do polegar; alvos de 44 pt ou mais; progresso visível nos fluxos; estados vazios que orientam; cor nunca é o único sinal; sem vermelho de punição; notificações e bloqueio discretos.

## Temas
Automático, claro e escuro (grafite).

## Momentos difíceis (v5)

Guia inicial em 3 passos: Hábitos → Motivos → Momentos (horário, como está). O primeiro plano já vem montado em Início parado, com a opção de Face ID. O que ajuda fica em Ajustes → Momentos difíceis.
As respostas alimentam o horário dos avisos, o plano do SOS, as ações de "Mais 5 minutos" e a pré-seleção do registro.

Notificações (exemplos): Ajustes → Lembretes → Ver exemplos → Início, Coisas boas, SOS ou Ofensiva.
