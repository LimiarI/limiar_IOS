# Identidade

- Nome: **Limiar**. Na loja: **Limiar: Mudança de Hábitos**, subtítulo **Sua pausa antes de agir** (decidido em 18/12; ver `docs/loja.md`). O rótulo "Livre há" saiu do app.
- Frase: "Sua pausa antes de agir".
- Identidade oficial: **Maré** (claro por padrão). Portal e Aurora são temas.
- Fonte: Sora só no nome "Limiar"; o resto usa a fonte do iPhone. Contadores do app (anel do Início, Dias seguidos, Bons hábitos): fonte do sistema heavy/bold, como eram. Widget: fonte do sistema mais leve (título 13 medium, "N dias" 30 bold numa linha só, relógio 21 semibold), pedido dele por ser pequeno.
- Cores: definidas em `App/Cores.swift`, iguais às do protótipo.

| Maré | Claro | Escuro |
| --- | --- | --- |
| Fundo | `#F1F7F5` | `#0B1614` |
| Texto | `#11241F` | `#EEF5F2` |
| Destaque | `#0E6B62` | `#4FD1B5` |
| SOS (tela e bolinha) | `#FF6F4E` | `#FF7D60` |
| Botão SOS (Início e widget) | `#C2452A` | `#C2452A` (texto branco, contraste 5,0) |

- Estudo das opções: `design/identidade.py` e o artefato https://claude.ai/artifact/SHfSRuLZ386kcjf6E6FAyR
- Falta: checar marcas parecidas no INPI.

## Ícone do app (18/12/2026)
- Desenho: a onda é a superfície da água que se acalma; o ponto âmbar pousa nela e deixa um reflexo. Três elementos, sem enfeite.
- Duas versões: **clara** (verde-mar `#0E6B62`, água `#1B8374`; é a oficial e a da App Store) e **escura** (fundo `#0A1F1C`, água `#16443C`; o iPhone usa quando a tela inicial está em Escuro). Não há versão tingida por enquanto (o sistema gera sozinho).
- O ícone escuro segue a aparência do iPhone, não o tema do app. Vale a partir do iOS 18; no iOS 17 aparece sempre o claro.
- Fonte: `design/gerar_icone.py` (gera `design/icone.svg`, `design/icone-escuro.svg` e os PNGs 1024 do `AppIcon`, sem transparência). Não editar os PNGs à mão.
- Exploração e decisão: artefato "Limiar: exploração do ícone" (6 direções, A escolhida e refinada).

## Interface (versão 1.2, 18/12/2026)
Aprovada no protótipo e levada ao app sem diferença. Fonte do protótipo: `design/gerar.py`.
- **Menu inferior:** 5 ícones do Tabler Icons (licença MIT, `docs/licencas.md`): casa (Início), alvo com flecha (Planos), caderno fechado (Diário), broto (Bons hábitos), controles horizontais (Ajustes). Traço 1,9 na grade de 24; ativo ganha miolo suave (22%; Ajustes 50%) e a cápsula; rótulo sempre do mesmo peso; inativo em "apagado".
- **Fundo e cartões (Maré claro):** fundo, linha e suave como sempre (o fundo mais escuro foi recusado). Cartão branco com contorno de 1 px e sombra suave; no escuro, sem sombra.
- **Tons por significado:** verde-mar (vontade vencida, plano), âmbar (conquistas, bons hábitos, folga; nunca terracota para folga), terracota suave (recaída: fundo `#FBE3DA`, tinta `#A9381D` no Maré claro), cinza (anotação). Valores dos outros temas em `App/Cores.swift`.
- **Carinhas (humor do Início e intensidade do SOS):** escala de 5 tons ao marcar: verde-folha, verde-mar, areia, âmbar, terracota suave. Não marcadas, ficam na cor do texto.
- **Detalhes:** ponto âmbar na ponta do anel do Início; checks de bons hábitos e das missões em âmbar com visto escuro; ícones de selo nos Bons hábitos em verde (o âmbar ali foi recusado).
- **Recusados em 18/12:** fundo mais escuro, mar animado atrás do SOS, chip grande "N dias seguidos" no Início, "Somado: N dias ›" no lugar do link, Sora nos números do app.

