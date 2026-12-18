# Identidade

- Nome: **Limiar**. Nome e frase da loja ainda serão trocados (o rótulo "Livre há" saiu do app).
- Frase: "Sua pausa antes de agir".
- Identidade oficial: **Maré** (claro por padrão). Portal e Aurora são temas.
- Fonte: Sora (só no nome "Limiar"); o resto usa a fonte do iPhone.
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
