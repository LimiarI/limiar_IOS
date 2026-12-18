# Retomada

Atualizado em 18/12/2026 (1.2.5: ícone novo do app, claro e escuro; antes, 1.2.4: Sora removida dos números; só o widget mudou de fonte; sem teste dele ainda).

## Situação
- **Versão atual:** 1.2.5 = 1.2.4 + ícone novo (A4 refinada, claro e escuro; ver `docs/identidade.md`); sem teste dele no iPhone. 1.2.4 = 1.2.3 + "Dias seguidos" e Bons hábitos também de volta à fonte do sistema (ele pediu: a fonte nova é só do widget; Sora só no nome Limiar). 1.2.3 = 1.2.2 + número do anel do Início de volta à fonte do sistema heavy (a Sora tinha entrado por engano; ele quer o contador como antes, a fonte nova é só do widget). Sora segue em "Dias seguidos" e no número de Bons hábitos. 1.2.2 = 1.2.1 + contador do widget com a fonte do widget de referência dele (SF normal, não arredondada; "N dias" numa linha só, 30 bold; relógio 21 semibold; título 13 medium; medidas estimadas pela foto). 1.2.1 = 1.2.0 + ícones dos bons hábitos de volta ao verde (checks seguem âmbar), botão "Novo plano" compacto, aviso flutuante dispensável arrastando (todas as telas). 1.2.0 (visual do protótipo aprovado em 18/12: menu com ícones Tabler, cores por significado, cartões com contorno e sombra, anel com ponto âmbar, carinhas de 5 tons, Sora nos números grandes, checks âmbar). A 1.1.18 foi a última testada no TestFlight antes dela.
- **Testado no iPhone pelo Kenidy:** 1.1.14 a 1.1.16 (nome, importar backup, Planos com deslize). A 1.1.17 foi testada no protótipo; no app ele ainda vai testar. Itens só do app, sem teste: transições, cápsula do menu, deslize no Diário, vibração, onda do SOS que corre, widget com pílula SOS, Calendário novo, Início com botões novos.
- Última versão que ele confirmou no aparelho: 1.1.16.

## Próximos passos
Em 18/12 ele pediu revisão completa (fluxo, conexões, design) e adiou os testes da 1.1.18. Regra: tudo primeiro no protótipo, ele valida, e só então sobe idêntico para o app.
1. **1.2.0 portada (18/12).** Falta ele testar no iPhone: menu, cores, carinhas, anel, cartões. Pendente: tela ou linha de licenças em Ajustes com o aviso MIT do Tabler (texto em `docs/licencas.md`). Ícones gerados por `python3 design/gerar_icones_aba.py` (não editar `App/IconesAba.swift` à mão).
   - **Menu:** 5 ícones próprios da família Tabler (MIT; incluir aviso de licença no app): casa (Início), alvo com flecha (Planos), caderno (Diário), broto (Bons hábitos), controles horizontais (Ajustes). Ativo = miolo preenchido a 22% (Ajustes 50%) além da cápsula; rótulo do mesmo peso; inativo na cor "apagado". Caminhos em `TABIC` (`design/gerar.py`), traço 1,9, grade 24. No app: trocar `Aba.icone` (Navegador.swift) por `Shape` com esses caminhos.
   - **Cor e profundidade (Maré claro):** fundo, linha e suave ficam como estavam (o fundo mais escuro foi recusado em 18/12); cartão branco com anel de 1 px e sombra suave. Tons novos: terracota claro `#FBE3DA` com tinta `#A9381D` (recaída, Forte/Demais), âmbar claro `#FFF0D2` com tinta `#8A5200` (bons hábitos, folga, Difícil). Selos por significado: verde-mar (vontade vencida, plano), âmbar (bons hábitos), terracota (recaída), cinza (anotação). Check dos bons hábitos e das missões em âmbar. Ponta do anel com bolinha âmbar. Carinhas (humor do Início e intensidade do SOS) ganham cor ao marcar, escala de 5 tons bem distintos (a primeira versão, com verde-mar e cinza, foi recusada por parecer igual): 0 verde-folha `#D3EED8`/tinta `#1F6B3A`, 1 verde-mar (destaque a 20% sobre o cartão)/tinta destaque, 2 areia `#EFE7D6`/tinta `#6B5A3A`, 3 âmbar claro, 4 terracota claro. No escuro: `#1E3A2A`/`#7BD99A` e `#3A3426`/`#D8C9A3`. Números grandes em Sora (anel, dias seguidos, bons hábitos). Folga em âmbar, nunca terracota. Outros temas e o escuro receberam só os tons novos; o ajuste de fundo é só do Maré claro.
   - **Início:** continua como estava. Mantido só o pontinho âmbar na ponta do anel. Recusados em 18/12: chip "N dias seguidos" (grande demais, chama atenção), "Somado: N dias ›" (informação demais) e o mar animado atrás do SOS.
   - Falta decidir/rever no app: ícones de outras telas ainda são símbolos do sistema (missões, Calendário); depois da validação, padronizar.
2. **Onda 4 feita (18/12): auditoria de dados e conexões.** Nenhum campo de `Dados` fica sem retorno. Faltavam na tabela de `docs/conexoes.md` (já incluídos): Aparência, Lembretes e Face ID. Sem aviso, mas com efeito na própria tela (permitido): contato do SOS, ações marcadas no SOS, dispensar convite. Pendente de decisão do produto: Planos ocupa uma aba e só serve ao SOS; Dias seguidos só abre pela chama; Progresso tem duas entradas (anel e "Ver progresso"); Padrões só abre pelo Diário.
3. **Portar para o app** (depois de validar o protótipo): menu, `Cores.swift` (tokens novos e fundo), selos por tom (`Selo` com parâmetro de tom), anel, humor, mar do Início, Sora nos números; atualizar `docs/fluxo.md` e a tela "Mapa do fluxo" se algo de fluxo mudar.
4. **Testes da 1.1.18** (roteiro abaixo) quando ele quiser; ajustes em ondas.
5. Pendências: ver abaixo.

### Roteiro de teste da 1.1.18
- **Início:** botão SOS terracota com texto branco (54 de altura); "Registrar recaída" na mesma largura, sem borda.
- **Widget pequeno:** número maior e pílula SOS embaixo; tocar na pílula abre o SOS. Widget médio: bloco SOS terracota. Testar com texto grande.
- **SOS "Só observe":** a onda corre e a bolinha acompanha a crista.
- **Calendário:** título do dia completo, linhas com ícone, bloco "No mês".
- **1.1.17:** transições, cápsula do menu, deslize no Diário, vibração, botão flutuante (lápis e "+"), tela "Novo bom hábito", explicações no Progresso.

## Pendências e pontos em aberto
- **Ícone (18/12):** aprovado por ele no chat de design/marca (A4 refinada). Falta ele ver no iPhone (claro e escuro) e, se o nome do app mudar, revisar o ícone e o texto da loja juntos.
- **Nome e frase da loja:** trocar (não gostou de "Livre há" nem do slogan). Nome de exibição no `project.yml`; na loja, em App Store Connect > Informações do app (bundle `app.limiar` e SKU não mudam). Atualizar também boas-vindas, ícone, subtítulo e palavras-chave.
- **Trilha do som:** hoje só a chuva (fade-in 4 s, em laço). Escolha de trilha em Ajustes fica para depois (`design/som/trilhas.py` tem as outras).
- **Servidor/banco de dados:** provável em breve. Quando vier: refazer exportar/importar/backup; tela de abertura com a cor do fundo e fade de 0,25 s; só então um carregamento tipo "esqueleto" faz sentido (dados locais abrem na hora).
- Contador: guarda só a data de início; relógio mexido à mão altera o tempo (aviso de "relógio voltou" foi recusado por ora). Troca de fuso não altera.
- Contador já iniciado na primeira abertura: relatado, não reproduzido.
- Antes de abril/2027: compilar com o SDK do iOS 27 (aviso ITMS-90725).
- Onda 6 (uso real por 1 a 2 semanas) e Onda 7 (marca no INPI, política de privacidade, loja, envio à revisão só com aprovação).

## Como trabalhar
- **Protótipo = o artefato** "Limiar: protótipo do app" (https://claude.ai/artifact/NyW1znDWftUSGzZ2dgPnqn, slug `b1f37208-feda-4730-9bda-5f688f6ea301`), sempre igual ao app. Fonte: `design/gerar.py` (nunca editar `design/project/`).
- Para atualizar: `python3 design/gerar.py` (imprime "96 45"), conferir JS (`new Function` no `<script>`), ver telas com `cd design && CHAVES=a,b ROTULO=x python3 prancha.py claro` (gera `/tmp/x-a.png`), `get_artifact` para a versão atual e `publish_files` (mode patch, `base_version`) com `project/Main.dc.html`, `project/canvas.json` e os quadros alterados. Dizer "atualizei o artefato", nunca "publiquei".
- Pranchas em PNG só quando ele pedir.
- Telas são prototipadas e aprovadas antes do código. Ele costuma testar o protótipo e aprovar por mensagem.
- Compilar: GitHub Actions (`Compilar` no push em `main`). TestFlight: `gh api -X POST repos/LimiarI/limiar_IOS/actions/workflows/testflight.yml/dispatches -f ref=main` (autorizado depois que `Compilar` passar; avisar a versão). Não empurrar commit de app enquanto um TestFlight está em andamento. Se a fila cancelar por falta de máquina, disparar `build.yml` de novo por `workflow_dispatch`. Commits só de docs/protótipo levam `[skip ci]`.
- Subir `MARKETING_VERSION` em `project.yml` a cada versão. Não há Swift local: só o CI compila.

## Decisões
- Nome **Limiar**; bundle `app.limiar` (não mudar). iPhone, sem Mac. Repositório público por enquanto.
- Identidade: Maré (claro por padrão); Portal e Aurora são temas. Botão SOS do Início e do widget: terracota `#C2452A` com texto branco (igual em todos os temas).
- Dados só no aparelho na versão 1; adulto; sem culpa (ver `CLAUDE.md`).
- Textos: "anotação", "vontade vencida", "dias seguidos", "O que quero mudar" (igual ao guia; "melhorar" foi descartado).
- Nome da pessoa: opcional; `saudacao` usa o nome inteiro se tiver até 12 caracteres, senão a primeira palavra; vazio no Modo discreto.
- Depois da versão 1: bloqueio de apps, login/servidor (ou iCloud) e Android.

## Histórico de versões
| Versão | O que entrou |
| --- | --- |
| 0.1 a 0.9 | Base, guia, contador, SOS, registro, diário, padrões, planos, bons hábitos, ofensiva, temas, lembretes, widgets, Respirar, calendário, escala de metas |
| 1.0.x | Retorno ao usuário, antes e depois no SOS, pensamento e resposta, resumo de 7 dias, textos revistos |
| 1.1.0 | Contexto do momento, vontade vencida declarada, avisos nos horários difíceis, revisão semanal, Exportar |
| 1.1.1 a 1.1.7 | SOS "Enfrentando um impulso" (ícone de boia), widget novo, Humor x vontades, textos maiores, sem atalhos no Início |
| 1.1.8 a 1.1.13 | "Seu progresso" no Início, widget verde escuro, menu inferior, avisos "X dias sem recaída", som de chuva, cartão de humor "Hoje está …", Ajuda com "Respirar 1 minuto" |
| 1.1.14 | SOS enxuto (sem barra no passo 1), avisos em pílula, meta e Desfazer no lugar, lápis flutuante, nome do usuário, Ajustes reordenado, versão no rodapé, Importar backup |
| 1.1.15 | "Tudo pronto" com plano em cartão; Meus dados (Exportar, Importar, Apagar) |
| 1.1.16 | Planos com lista nativa e deslize para apagar |
| 1.1.17 | Transições, botão flutuante único, Novo bom hábito, Diário em lista nativa com ícones e resumo, Progresso com explicações, vibração leve |
| 1.1.18 | Botão SOS terracota e recaída suave no Início, widget pequeno com pílula SOS, Calendário reorganizado, onda do SOS que corre |
| 1.2.4 | Números de Dias seguidos e Bons hábitos de volta à fonte de antes |
| 1.2.3 | Contador do Início volta à fonte de antes |
| 1.2.2 | Widget: contador na fonte do sistema, mais leve, "N dias" na mesma linha e tamanho |
| 1.2.5 | Ícone novo do app: onda-superfície com ponto pousado e reflexo; versões clara e escura (iOS 18+) |
| 1.2.1 | Bons hábitos com ícones verdes, "Novo plano" menor, aviso flutuante arrastável para baixo ou para os lados |
| 1.2.0 | Visual do protótipo: ícones do menu (Tabler), cores por significado, cartões com contorno e sombra, ponto âmbar no anel, carinhas em 5 tons, Sora nos números grandes, checks âmbar |

## Detalhes técnicos que ajudam
- Dados em UserDefaults (`Dados` Codable); campos novos são opcionais. `Loja.avisar(...)` mostra a pílula e vibra.
- O widget pequeno só aceita um link; por isso a pílula SOS é um botão com ação (`Compartilhado/AbrirSOS.swift`, `AbrirSOSIntent`) que guarda o destino no grupo do app (`destinoPendente`); `RaizView.lerDestinoPendente()` lê ao abrir ou voltar ao primeiro plano.
- Cores: `App/Cores.swift` (inclui `sosBotao`, usada também pelo widget). Transições: `PrincipalView` (Navegador.swift), `SOSView`, `RaizView`; `Surge` e `EncolheAoToque` em Componentes.swift; `MarVivo` em Formas.swift.
- Protótipo: regras de chaves em f-strings (nos buracos do template, `{{{{ x }}}}`; em strings comuns, `{{ x }}`). No protótipo, nomes aninhados como `info.total.on` não funcionam: usar nomes simples (`infoTotalOn`).
- Linguagem do chat: português, curto e direto (leitura no celular), em ondas (um objetivo, 2 a 4 passos, "pronto quando").

## Links
- Protótipo: https://claude.ai/artifact/NyW1znDWftUSGzZ2dgPnqn
- Identidade: https://claude.ai/artifact/SHfSRuLZ386kcjf6E6FAyR
