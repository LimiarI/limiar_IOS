# Retomada

Atualizado em 17/12/2026.

## Situação
- **Versão atual:** 1.0.1, com textos revistos, sobre a 1.0.0 das quatro ondas da revisão (`docs/revisao-0.9.1.md`).
- **Ainda não testada no iPhone.** Último teste confirmado: 0.2.
- **Onda 6 (testes):** atual.

## Próximos passos
1. **Testar a 1.0.1 no iPhone** (roteiro passado no chat: retorno, SOS, registro, avisos, widgets).
2. **Ver se os textos novos estão claros** (`docs/compreensao.md`).
3. Ajustes que saírem do teste.

## Pendências e pontos em aberto
- Protótipo ainda mostra as telas antigas: a 1.0.0 foi codificada antes da aprovação, a pedido. Atualizar `design/gerar.py` (inclusive "Mapa do fluxo") depois do teste.
- Sem tela "Seu dia" e sem recorde no Início (cortes).
- O registro não vem mais pré-marcado; os sentimentos da pessoa só aparecem primeiro.
- Contador já iniciado na primeira abertura: relatado, não reproduzido.
- Antes de abril/2027: compilar com o SDK do iOS 27 (aviso ITMS-90725).

## Ondas 6 e 7
**Onda 6:** uso real por 1 a 2 semanas; convidar poucas pessoas adultas; revisar textos, acessibilidade e tema escuro; decidir login/servidor ou só iCloud.
Pronto quando: uma semana de uso sem erro grave.

**Onda 7:** checar marca (INPI); política de privacidade, textos e imagens da loja; envio à revisão (só com aprovação).
Pronto quando: disponível na App Store.

## Decisões
- Nome **Limiar**; na loja "Limiar: Livre há". Bundle ID `app.limiar` (não mudar).
- iPhone, sem Mac: compilação e envio pelo GitHub Actions.
- Repositório público por enquanto; fechar quando o projeto avançar.
- Identidade oficial: Maré (claro por padrão). Portal e Aurora são temas.
- Telas são prototipadas e aprovadas antes do código.
- Depois da versão 1: bloqueio de apps, login/servidor (ou iCloud) e Android.

## Histórico de versões
| Versão | O que entrou |
| --- | --- |
| 0.1 a 0.2 | Base, TestFlight, guia inicial, plano e Face ID |
| 0.3 a 0.6 | Contador, SOS, registro, diário, padrões, planos, bons hábitos, ofensiva |
| 0.7.x | Ajustes, temas, lembretes, gestos, contador menor, slogan e Face ID |
| 0.8.x | Widgets (pequeno e médio) e som de mar |
| 0.9.0 | Respirar, Motivos no Início, registro simples, calendário, editar lista, conexões |
| 0.9.1 | Nova escala de metas |
| 1.0.0 | Retorno ao usuário, antes e depois no SOS, pensamento e resposta, resumo de 7 dias, avisos, correções |

## Links
- Protótipo: https://claude.ai/artifact/NyW1znDWftUSGzZ2dgPnqn
- Identidade: https://claude.ai/artifact/SHfSRuLZ386kcjf6E6FAyR

## 1.1.0 (build 18, TestFlight run 18) — 17/12/2026
- Contexto do momento (Core/Contexto.swift): faixa do dia, 3 níveis (<3 genérico, 3–5 cauteloso, ≥6 firme); aparece no SOS, na recaída e no convite de plano.
- "Vontade vencida" declarada pela pessoa (SOS <1 min pergunta; anotação tem "Venci uma vontade agora").
- Correções: apagar vitória baixa o total; hábitos não se misturam; padrão só com pico; recaída sem "dias seguidos"; cópia de segurança se os dados não abrirem.
- Avisos nos horários difíceis das anotações (opção em Ajustes); revisão semanal; "Somado" no início; Exportar meus dados.
- Pendente: teste dele no iPhone; atualizar protótipo (design/gerar.py), Mapa do fluxo, docs/conexoes.md e docs/fluxo.md com as funções novas.

## 1.1.4 (TestFlight run 19) — 17/12/2026
- 1.1.1 botão SOS estático · 1.1.2 chama cor de fogo em pílula neutra · 1.1.3 botão "SOS: Enfrentando um Impulso" · 1.1.4 widget no estilo do protótipo (alinhado à esquerda, "N dias" grande, cronômetro na cor de destaque, fundo em degradê).
- Protótipo (design/gerar.py) atualizado ao app; pranchas em design/pranchas/ (gerar com python3 design/prancha.py claro|escuro).
- Pendente: teste dele no iPhone (1.0.0 a 1.1.4); atualizar docs/conexoes.md e docs/fluxo.md com contexto/venci/avisos/exportar.

## Pendências anotadas — 17/12/2026
- TROCAR NOME E SLOGAN do app (Kenidy não gostou de "Livre há" nem do slogan). Nome fica no project.yml (nome de exibição) e em App Store Connect > Informações do app (editável; bundle ID e SKU não mudam). Atualizar também: tela de boas-vindas, ícone/logotipo, textos "limiar", subtítulo e palavras-chave da loja.
- 1.1.6: tirada a linha de atalhos (Respirar/Motivos/Anotar) do Início; chama dos dias seguidos com contraste 3:1 no claro (Color.chama).
- Revisão visual (texto da outra IA) analisada; nada aplicado além do acima. Pendentes P1/P2 abaixo (aguardam o OK dele): SOS em minúscula ("impulso"), ícone `lifepreserver`, tom do SOS, textos caption/caption2, humor cruzado com vontades.
- TestFlight: parar de enviar a cada ajuste; enviar em lote, quando ele pedir ou ao fechar um conjunto de mudanças. Última versão no TestFlight: 1.1.5 (20).

## 1.1.7 — 17/12/2026 (aprovado por ele: pacote de design)
- SOS: "SOS: Enfrentando um impulso", ícone lifepreserver, laranja #F4805F (Maré claro). Início: sem atalhos, blocos com respiro flexível. Textos caption→footnote (caption2→caption). Humor x vontades (Core/Humor.swift) em Padrões. Rótulo do contador "Firme há" (provisório, em Compartilhado/Resumo.swift: Rotulos.contador). Chama com Color.chama.
- Protótipo e pranchas atualizados (design/gerar.py, design/prancha.py). REGRA: a cada mudança de tela no app, atualizar o protótipo na mesma versão.
- Nome e slogan ainda a trocar.

## Protótipo = artefato (Design) — 17/12/2026
- "Atualizar o protótipo" significa atualizar o ARTEFATO "Limiar: protótipo do app" (https://claude.ai/artifact/NyW1znDWftUSGzZ2dgPnqn, slug b1f37208-feda-4730-9bda-5f688f6ea301), não só design/gerar.py.
- Como: rodar `python3 design/gerar.py`, conferir a prancha (`design/prancha.py`) e publicar de design/project/ no artefato (publish_files, mode patch, Main, Fluxo, canvas.json e quadros novos/alterados). Ler o canvas.json do artefato antes, para não desfazer posições mexidas por ele.
- Atualizado em 17/12 para a 1.1.7 (versão 1797553481-1e52 do artefato).
- Pranchas (PNG) só quando o Kenidy pedir (17/12). O artefato segue atualizado a cada versão.
- 17/12 20:35: Início redesenhado SÓ NO PROTÓTIPO (artefato atualizado, app ainda não): "Seu progresso" dentro do círculo, acima do número; "dias sem recaída" abaixo; "próxima meta" fora do círculo; topo só com hábito e chama; chip de recorde removido do Início; "Somado: X · Ver progresso ›" mantido. Falta o Kenidy aprovar; depois aplicar no app (InicioView, Rotulos.contador) e no widget, na próxima remessa do TestFlight.
- 17/12 20:36: protótipo navegável (Main) agora guarda o progresso no navegador (localStorage `limiar.proto.v1`: tela, escolhas do guia, marcas, tema, contador). Quadros usam `fixo="true"` e não guardam. Para recomeçar o guia: Ajustes › Apagar meus dados (ou limpar dados do site).
- 17/12 20:44: Início (protótipo): círculo 236pt; dentro: "Seu progresso", "3 dias" (número 60 + unidade), cronômetro, "sem recaída" abaixo; meta fora. Ainda só no protótipo, aguardando aprovação para aplicar no app e no widget.
- 17/12 20:46: menu inferior no protótipo: ícones 26 (era 22), traço 1.8, rótulo 12 semibold em tom escuro (não "apagado"), aba ativa com pílula 60pt mais marcada + rótulo 800, linha fina no topo. Meta junto do "Somado". Real hoje: ícone 19 light, caption2, cor apagado → aplicar em BarraAbas (Navegador.swift) após aprovação.
- 17/12 20:50: humor no Início, só no protótipo por ora (aprovação pendente): cartão de altura fixa (título de 1 linha); ao tocar, o título vira "✓ Anotado. Fica no seu calendário." por ~3,5 s (sem faixa no topo); frase de apoio e texto do plano saem do cartão; em "Muito mal" o título vira "Dia pesado? Falar com alguém ›". No app (HumorView): remover `respostas`, plano e botão extra; trocar loja.avisar do humor por confirmação no cartão (exceção à regra do avisar, só aqui); "dias seguidos" já aparece na pílula da chama. Também: faixa de retorno (RetornoView) cobre a barra do topo; reavaliar posição nas outras telas.
- 17/12 20:50: tirar "livre há" de vez. Protótipo já atualizado (Lembretes e Notificações: "Você está há X dias sem recaída." / "X dias sem recaída."). No app: Avisos.swift:70 e AjustesView.swift:317 (usar dia/dias), Rotulos.contador → "Seu progresso", widget com rótulo "Sem recaída" no alto (ou "Seu progresso" + "sem recaída" abaixo se couber), fundo do widget Maré claro (opções A–D, aguardando escolha; recomendado C #BFE0D9). Testar widget com texto grande e iPhone menor.

## 1.1.8 (17/12/2026) — Seu progresso, widget C, menu, avisos
- Início: sem título no topo (hábito à esquerda, chama à direita); círculo 236 com "Seu progresso", "3 dias", cronômetro e "sem recaída"; "próxima meta" + "Somado" agrupados abaixo. Rotulos.contador = "Seu progresso".
- Widget: rótulo "Sem recaída" no alto, fundo liso destaque 20% sobre o fundo do tema (opção C), número 48.
- Menu inferior: ícone 24, rótulo caption semibold, aba ativa com pílula 60pt, linha fina no topo.
- Avisos: "X dia(s) sem recaída." (aviso do horário difícil e exemplo em Lembretes). Sumiu o "livre há".
- FICA PARA 1.1.9: cartão de humor de altura fixa (aguardando aprovação do Kenidy).
- Para testar: Início (espaços, círculo com 3 dígitos), widget pequeno e médio no Maré claro/escuro e com texto grande, menu inferior, aviso de teste em Ajustes › Lembretes.
- 17/12 20:52: humor (protótipo, versão para 1.1.9): sem mensagem que some. O título do cartão vira "Hoje: Bem" (nome do que a pessoa marcou) e fica; rosto marcado em destaque; "Muito mal" → "Dia pesado? Falar com alguém ›". Substitui a versão "✓ Anotado" de 3,5 s. Aguardando aprovação.
- 17/12 20:55: humor v3 (protótipo, para 1.1.9): título "Hoje está ótimo/bem/mais ou menos/difícil/pesado" (fixo, 1 linha); em "difícil" link "Respirar 1 minuto ›" (abre Só respirar); em "pesado" link "Falar com alguém ›". Aguardando aprovação. Checar se a tela Ajuda oferece "Respirar um minuto" antes dos contatos externos.

## Trilhas calmas para a respiração (17/12 20:58) — em escolha
- Som atual (mar sintetizado, ciclo de 10 s, `App/Som.swift` + `App/Sons/respiracao.wav`) é considerado agudo e alto. Plano: trocar por trilhas calmas sintetizadas por `design/som/trilhas.py` (laços de 60 s sem emenda, ~-30 dBFS, sem agudos, centróide ~400 Hz para soar em alto-falante de celular). Amostras enviadas: 1 Névoa (pads), 2 Piano lo-fi (piano suave + vinil leve), 3 Chuva e sinos.
- A decidir com o Kenidy: ficar com 1 ou oferecer as 3 para escolher; volume padrão mais baixo; opção "sem som" continua.
- Implementação (depois de escolher): AVAudioPlayer em laço com fade de entrada/saída ~2 s, `.playback` + `.mixWithOthers`, escolha em Ajustes (campo opcional em Dados), WAV mono 22,05 kHz (~2,6 MB cada). Registrar na tabela de docs/conexoes.md (escolha de som → SOS e Respirar).
- 17/12 21:05: trilhas v2 enviadas (mais diferentes): 1 Névoa = só colchão de acordes que "respira" a cada 10 s no ritmo do círculo + brilho alto lento; 2 Piano lo-fi = piano em primeiro plano (melodia + oitava grave), pulso leve de coração 60/min, escova suave, vinil; 3 Chuva = chuva como protagonista (fina + grossa, rajadas lentas, pingos, trovão distante), acordes quase sumidos. Aguardando escolha/ajustes.
- 17/12 21:12: trilhas v3 (pedido: mais alegres, chuva só chuva + piano baixinho). Tudo em tom maior (C–F–C–G), melodia em pentatônica mais brilhante. Névoa: pads maiores que respiram a cada 10 s. Piano alegre: melodia à frente + pulso leve. Chuva: só chuva (fina+grossa, rajadas, pingos, trovão distante) com piano espaçado e baixo. Aguardando escolha.
- 17/12 21:25: chuva v4 escurecida (sem pingos agudos, corte 2,8 kHz, só 3,5% acima de 2 kHz). Névoa e Piano alegre v3 mantidas.
- 17/12 21:30: chuva v5, piano ainda mais baixo (0,16 → 0,07).
- 17/12 21:35: chuva v5 aprovada. Requisito do som no app: começar com volume baixo e subir gradualmente (fade-in ~4 s, de 0 até volume final baixo); fade-out ao parar. Falta ele dizer quais trilhas entram (só chuva ou as 3 com escolha em Ajustes).
- 17/12 21:40: 1.1.9 = só o som novo (chuva v5 em laço, fade-in 4 s, fade-out 1,5 s, volume 0,8; App/Som.swift + App/Sons/chuva.wav; respiracao.wav removido). Escolha de trilha em Ajustes fica para depois. Cartão de humor continua pendente (1.1.10).
- 17/12 21:50: 1.1.8 NÃO chegou ao TestFlight (runner macOS sem capacidade, falhou após 15 min). 1.1.9 compilou e foi disparada ao TestFlight (inclui tudo da 1.1.8).
- 17/12 21:55: 1.1.10 = cartão de humor novo no app (altura fixa, "Hoje está …", link Respirar 1 minuto/Falar com alguém, sem faixa no topo). Usuário notou que não veio na 1.1.9 (eu tinha avisado que ficava para depois).
- 17/12 22:05: auditoria do combinado. Pendentes: tela Ajuda sem 'Respirar um minuto' primeiro (dia pesado); Mapa do fluxo do protótipo com humor→Respirar/Ajuda; escolha de trilhas em Ajustes; nome/frase do app (docs/identidade.md ainda 'Firme há'); faixa do topo (RetornoView) sobrepõe o anel em outras telas. 1.1.10 disparada ao TestFlight.
- 17/12 22:20: 1.1.11 = Ajuda com 'Respirar 1 minuto antes' (só vindo do Início), faixa do topo com sombra/mais respiro, protótipo e mapa atualizados. Widget: usuário acha apagado, pediu moldura/borda verde no protótipo antes de codar.
- 17/12 22:40: 1.1.12 = menu inferior ícones 21pt (eram 24, ficou grande); widget no estilo verde escuro + texto claro (tema claro: fundo=destaque escurecido; tema escuro: fundo escuro esverdeado), como o print do widget do Claude que ele mandou.
- 17/12 23:00: 1.1.13 = menu inferior: ícones 20pt, cápsula 54x30, folga 8 em cima/2 embaixo. Em análise (não feito): tirar a barra 'Quão forte está a vontade?' do SOS passo 1 (mover 'antes' para o passo 2, 'depois' só na Vitória) e enxugar as faixas de retorno (loja.avisar): manter só onde o efeito não aparece na própria tela; resto vira retorno no lugar (ex.: respiração concluída no contador). Aguardando aprovação no protótipo.
- 17/12 23:30: protótipo atualizado (aprovar antes de codar): (1) aviso vira pílula pequena flutuante embaixo (não empurra); (2) meta batida sem faixa: a linha 'próxima meta' vira '🏆 Meta alcançada: 6 horas' no mesmo lugar, sem mudar altura (Início estático); (3) SOS: sem barra de vontade no passo 1; passo 2 'Quão forte está a vontade?' (antes); Vitória 'Como ficou a vontade?' (depois). Nota: o app real estava diferente do protótipo (tinha barra no passo 1). Falta: regra de quais avisos somem (tabela enviada ao usuário).
- 17/12 23:50: protótipo: corrigido plano novo (estado próprio novoSe/novoEntao, placeholder, Salvar plano adiciona à lista em Planos) e salvamento de progresso agora também no db do artefato (pieces/estado) além do localStorage (localStorage some entre versões publicadas). Pendente: usuário confirmar que agora persiste ao reabrir.
- 18/12 00:10: protótipo v2 aprovações: pílula do Início troca de lugar com 'Registrar recaída' (sem sobrepor), pílula clara com borda accent, Diário com lápis flutuante (FAB) à direita, chave 'Conta como vontade vencida' no registro funcionando, respirar com círculo maior, textos com menos 'vontade' (Só observe / Quão forte está agora? / E agora, como ficou? / Já passou?). Meta batida: só no quadro 'Início com meta' (seção Início e progresso).
- 18/12 00:25: protótipo: tela de anotação revisada (títulos 'Como você se sentia?', 'Onde você estava?', chip 'Venci uma vontade' só em Nova anotação, 'Cancelar' em vez de 'Pular' no novo, helper do SOS removido); lápis do Diário mais alto (bottom 132). Falta aprovar para aplicar no app 1.1.14 (junto: pílula no lugar, SOS sem barra no passo 1, textos sem repetir 'vontade', FAB do Diário, meta sem empurrar).
- 18/12 00:45: protótipo: campo único 'Como podemos chamar você?' (opcional, Pular) no guia (passo 1 de 4) + Ajustes › Seu nome; regra: ≤12 caracteres usa inteiro, senão primeira palavra; sem nome ou com Modo discreto ligado, frases padrão. Frases com nome: SOS passo 1 ('Respire comigo, Ana'), Vitória ('Você venceu, Ana'), Recaída ('Que bom que você veio contar, Ana.'), Tudo pronto, notificação da manhã. Ajustes reordenado (Meu caminho, Apoio, Preferências, Privacidade e dados) + 'Limiar · versão X' no rodapé (lida do project.yml). 'Nome discreto' vira 'Modo discreto' (esconde hábito e nome). Aguardando aprovação para aplicar no app (1.1.14): nome, versão no Ajustes, Ajustes reordenado, pílula, FAB, SOS enxuto, textos, anotação.

## 1.1.14 (18/12/2026) — tudo aprovado no protótipo
- SOS: sem barra no passo 1; "Quão forte está agora?" no passo "Só observe"; Vitória "E agora, como ficou?" e "Intensidade: A → B". Textos "Já passou?" / "Sim, passou".
- Avisos: pílula pequena embaixo (RetornoView), 3 s; removidos onde o efeito aparece na tela. Início: "Nova contagem iniciada · Desfazer" (15 s) no lugar de "Registrar recaída"; "🏆 Meta alcançada: X" no lugar da próxima meta (toque fecha).
- Diário: lápis flutuante; Registro com textos novos e chip "Venci uma vontade" só em Nova anotação.
- Respirar: círculo maior; aviso só ao concluir a tela Respirar.
- Nome: 1ª pergunta do guia (guia agora tem 4 passos), Ajustes › Seu nome, Dados.nomePessoa (opcional); saudacao: ≤12 caracteres inteiro, senão 1ª palavra; vazio se Modo discreto.
- Ajustes: ordem Meu caminho, Apoio, Preferências, Privacidade e dados; "Modo discreto"; versão no rodapé; Importar backup (e "Já tenho um backup" nas boas-vindas).
- Não testado no iPhone. Contador usa só data de início, então backup mantém o tempo certo.
- 18/12 00:25: protótipo (para 1.1.15, aguardando aprovação): plano 'Quando for de noite e sentir tédio, eu vou respirar 6 vezes.' (acrescenta 'eu vou'; sugestão sem 'eu sentir'); removidos avisos 'Tudo fica só neste iPhone' e 'Fica só neste iPhone'; Ajustes: Exportar/Importar/Apagar ficam dentro de 'Meus dados' (grupo Privacidade: Face ID, Modo discreto, Meus dados). Obs.: com servidor, backup/exportar/importar serão refeitos.
- 18/12 00:35: protótipo 'Tudo pronto': 'Seu primeiro plano' como título e cartão branco com borda de destaque, 'Quando …' e 'Eu vou …' em duas linhas rotuladas, botão 'Editar plano' (antes parecia balão de ajuda). Frase do plano volta ao texto original ('vou'). Para 1.1.15 com 'Meus dados'.

## 1.1.15 (18/12/2026)
- Tudo pronto: plano em cartão (Quando / Eu vou, Editar plano); sem 'só neste iPhone'. Ajustes: Exportar, Importar e Apagar dentro de 'Meus dados'.

## 1.1.16 (18/12/2026)
- Planos: lista nativa com deslize para apagar (swipeActions), sem engasgos e sem acionar o interruptor por engano. Diário: gesto de deslizar sem reconstruir a linha durante o arrasto.

## Para a 1.1.17 (protótipo atualizado em 18/12, aguardando teste e aprovação)
- Transições (protótipo em CSS; no app, SwiftUI): abas = fade 0,2 s + cápsula do menu desliza; telas de detalhe = entram da direita 0,3 s; SOS passo 1 e Respirar = fade + zoom leve 0,35 s; passos do SOS/guia = deslizam 0,3 s; Vitória = título e depois o resto em sequência 0,4 s; listas = linha entra/sai 0,25 s; trocas no lugar (meta, Desfazer, humor) = fade 0,2 s; botões encolhem 3% ao toque; "Reduzir movimento" vira só fade.
- Botão flutuante único (56, direita 20, bottom 40): lápis no Diário, "+" em Bons hábitos (abre tela "Novo bom hábito"); listas ganham espaço no fim para o botão não cobrir.
- Diário: faixa da semana com ícone por tipo (onda = vontade vencida, lápis = anotação, seta = recaída) + legenda; "Seus últimos 7 dias" em linhas com ícone e número.
- Progresso: cartões e títulos tocáveis abrem uma explicação curta (somado, recorde, vencidas com atalho ao Diário, melhores tempos, marcos).
- Diário: trocar o gesto de deslizar por lista nativa com swipeActions (mesmo padrão dos Planos); hoje o deslize abre a anotação por engano.
- FUTURO (quando houver servidor): tela de abertura com a cor do fundo e fade de 0,25 s ao entrar; só aí um carregamento tipo "esqueleto" faz sentido (dados locais carregam na hora).

## 1.1.17 (18/12) — enviada para teste
- Transições: abas (fade 0,2 s + cápsula do menu desliza), telas de detalhe entram da direita, SOS/Respirar fade + zoom leve, passos do SOS e do guia deslizam, Vitória em sequência, trocas no lugar (meta, Desfazer) em fade, botões encolhem ao toque, vibração leve a cada aviso, "Reduzir movimento" vira só fade.
- Botão flutuante único (`BotaoFlutuante`): lápis no Diário, "+" nos Bons hábitos (abre "Novo bom hábito", `Fluxo.novaBoa`).
- Diário: lista nativa com deslizar para apagar (igual aos Planos; `Deslizavel` removido); semana com ícone por tipo + legenda; "Seus últimos 7 dias" em linhas com número.
- Progresso: cartões e títulos abrem explicação curta ("Ver no Diário" em vencidas).
- Protótipo: Progresso e link "Ver progresso" corrigidos, contraste das explicações, estrela do Diário trocada por traço (check).
- A testar no iPhone: transições, cápsula do menu, deslize no Diário, vibração, botão flutuante, explicações do Progresso.
- 18/12 08:00: 1.1.17 compilou e foi enviada ao TestFlight. Widget pequeno: proposta desenhada no chat (texto sobe, "dias" 40/16, cronômetro 16, pílula SOS com ícone de boia embaixo, 34 de altura), aguardando aprovação; depois aplicar em `Widgets/LimiarWidgets.swift` (pequeno) e no protótipo. Médio fica como está.
- 18/12 08:20: no app, a onda do SOS "Só observe" nunca andou (só a bolinha subia e descia; o protótipo tinha `corre`). Feito `MarVivo` (Formas.swift): a onda corre e a bolinha acompanha a crista; parada com Reduzir movimento. Sobe na próxima versão. Protótipo Início: SOS 54 de altura, texto 17 semibold, margens 32; "Registrar recaída" na mesma largura, sem borda, fundo suave. Widget: opções A/B/C desenhadas no chat (recomendo C: terracota #C2452A + texto branco; número 42, cronômetro 17, pílula 30); aguardando escolha.
- 18/12 08:30: escolhido o botão SOS C (terracota #C2452A, texto branco, contraste 5,0) para widget e Início. Protótipo do Início já está assim; Calendário reaprojetado no protótipo (dia escolhido com anel, título "Quinta-feira, 17 de dezembro", linhas com ícone, bloco "No mês" com Dias com atividade / Vontades vencidas / Hábito mais marcado). Para a 1.1.18 (aguardando aprovação): aplicar no app (InicioView botão SOS 54 + recaída suave mesma largura; CalendarioView; widget pequeno com pílula SOS; cor `sosBotao` nova; onda MarVivo já está no main). Mantido "O que quero mudar" (igual ao guia).
