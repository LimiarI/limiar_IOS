# Retomada

Atualizado em 18/12/2026 (app na 1.2.5, no TestFlight; visual novo ainda sem teste dele no iPhone).

## Situação
- **Versão atual:** 1.2.5, no TestFlight (18/12). A última que ele confirmou no iPhone foi a 1.1.16; da 1.1.17 em diante ele ainda não testou no aparelho.
- **O que mudou de 18/12 em diante (1.2.0 a 1.2.5):**
  - 1.2.0: visual aprovado no protótipo (menu, cores por significado, cartões, anel, carinhas, checks).
  - 1.2.1: ícones de Bons hábitos de volta ao verde, "Novo plano" compacto, aviso flutuante arrastável.
  - 1.2.2: contador do widget com fonte mais leve (só o widget).
  - 1.2.3 e 1.2.4: números do app (anel do Início, Dias seguidos, Bons hábitos) de volta à fonte de antes.
  - 1.2.5: ícone novo do app, claro e escuro (feito no chat de design e marca).
- **Há mais de um chat mexendo no repositório** (este, de produto, e um de design e marca). Sempre `git pull` antes de começar e antes de subir versão.

## Próximos passos
**Plano até a publicação (decidido em 18/12):** a primeira publicação já sai com conta e servidor (Supabase), login obrigatório (Apple, Google, e-mail), offline primeiro, sem criptografia de ponta a ponta, acesso por linha em tudo. Assinatura mensal e anual vem depois do servidor.
- **Plano completo, decisões e lista de contas: `docs/servidor.md`.** Onda 1: passos 1 e 2 prontos e verdes no CI em 18/12 (motor `Sincronia.swift` e `DadosSync.swift`, dados em itens e de volta, contador refeito pelas recaídas, testes de dois aparelhos). Próximo: passo 3, ligar à `Loja` (copiar `Dados`↔`DadosSync`, fila local, identificador do aparelho) sem mudar nada para a pessoa; depois passo 4, conferir no iPhone dele.
- **Trilha do servidor, em ondas:** (1) registros com identificador e fila offline, ainda sem servidor, dados atuais abrem iguais; (2) telas de login e conta, prototipadas e aprovadas; (3) servidor e login (Apple, Google, e-mail) com RLS e testes de isolamento; (4) sincronização, migração dos dados locais e exclusão de conta; (5) política de privacidade, LGPD, textos da loja e conta de demonstração para a Apple; (6) uso real e beta externo; (7) envio à revisão, só com aprovação dele.
- **Depois:** assinatura (StoreKit 2; Play Billing no Android), Android, avisos pontuais de avanço (ver `docs/ideias.md`).
- **Cuidados do servidor:** plano grátis do Supabase pausa após 1 semana sem atividade e não tem backup automático. Fazer backup próprio diário, criptografado (age) e guardado em repositório privado, nunca como artefato deste repositório público (artefato público pode ser baixado por qualquer pessoa logada); manter ativo com um workflow agendado no GitHub (a cada 3 dias) que chama uma função `ping()` do banco, que grava a hora numa tabela (só a chave pública no app, nada de `service_role`); os dois nascem na onda 3, com o projeto do Supabase; subir para o Pro ao chegar a ~300 MB de banco, ~1.000 usuários ativos ou os primeiros assinantes. O aparelho guarda cópia completa, então dá para reenviar.
- **Supabase (18/12):** projeto `limiar` criado (São Paulo, plano grátis, RLS automático ligado, Data API sem acesso automático a tabelas novas). Esquema em `supabase/` aplicado e teste de isolamento passou. Falta: login Apple, Google e e-mail; SMTP próprio (precisa de domínio); GitHub Actions de manter ativo e backup (precisa de segredos). A rede da sessão do Claude não alcança o Supabase: conferências no projeto real dependem dele ou do GitHub Actions.
- **Contas que só ele cria:** Supabase, cliente de login do Google, Entrar com Apple no portal; contrato de apps pagos no App Store Connect.

1. **Ele testar no iPhone a 1.2.x** (roteiro abaixo) e relatar; corrigir em ondas. Em andamento ("sem novas objeções" em 18/12, segue avaliando).
2. **Licenças:** colocar em Ajustes uma linha "Licenças" com o aviso MIT do Tabler (texto pronto em `docs/licencas.md`). Antes, atualizar `docs/fluxo.md`, `docs/conexoes.md` e a tela "Mapa do fluxo" do protótipo, porque nasce uma tela.
3. **Decisões de produto em aberto** (da auditoria de 18/12; nada quebrado, só dúvidas): Planos ocupa uma aba e só serve ao SOS; Dias seguidos só abre pela chama; Progresso tem duas entradas (anel e "Ver progresso"); Padrões só abre pelo Diário. Sugestão: não mexer em fluxo junto com visual.
4. **Padronizar ícones das outras telas** (missões, Calendário, selos ainda em símbolos do sistema); só depois de ele validar o menu no aparelho.
5. Itens das pendências abaixo (loja, trilha do som, servidor, SDK do iOS 27, ondas 6 e 7).

### Roteiro de teste (1.1.17 em diante)
- **Menu:** forma e peso dos 5 ícones no claro e no escuro; ativo com miolo suave.
- **Cores e cartões:** cartão branco com contorno fino e sombra leve nos três temas; selos por significado (recaída terracota suave, anotação cinza, bons hábitos e conquistas em âmbar).
- **Início:** anel com ponto âmbar; contador na fonte de antes; carinhas do humor com 5 cores ao marcar; botão SOS terracota; "Registrar recaída" sem borda.
- **SOS:** carinhas de intensidade com 5 cores; "Só observe" com a onda que corre.
- **Aviso flutuante:** arrastar para baixo ou para os lados faz sumir; arrasto curto volta ao lugar; vale em todas as telas.
- **Planos:** botão "Novo plano" compacto, menor que o SOS.
- **Widget:** pequeno com contador mais leve ("N dias" numa linha) e pílula SOS que abre o SOS; médio com bloco SOS; testar com texto grande.
- **Ícone do app:** claro e escuro (iOS 18 ou mais) na tela inicial.
- **Antes (1.1.17 e 1.1.18):** transições, deslize no Diário, vibração, botão flutuante, Novo bom hábito, explicações no Progresso, Calendário reorganizado.

## Pendências e pontos em aberto
- **Ícone (18/12):** aprovado por ele no chat de design e marca (A4 refinada), já na 1.2.5. Falta ele ver no iPhone (claro e escuro) e, se o nome do app mudar, revisar o ícone e o texto da loja juntos.
- **Loja (decidido em 18/12):** nome "Limiar: Mudança de Hábitos" e subtítulo "Sua pausa antes de agir"; textos e checklist em `docs/loja.md`. Falta ele editar nome e subtítulo no App Store Connect (Informações do app) e o app aceitar o nome. Nome na tela do iPhone continua "Limiar". Ainda pendente: palavras-chave e descrição (rascunhos prontos), INPI, política de privacidade, capturas de tela.
- **Trilha do som:** hoje só a chuva (fade-in 4 s, em laço). Escolha de trilha em Ajustes fica para depois (`design/som/trilhas.py` tem as outras).
- **Servidor/banco de dados:** decidido em 18/12 (ver Próximos passos). Ao fazer: refazer exportar/importar/backup; tela de abertura com a cor do fundo e fade de 0,25 s; só então um carregamento tipo "esqueleto" faz sentido (dados locais abrem na hora).
- Contador: guarda só a data de início; relógio mexido à mão altera o tempo (aviso de "relógio voltou" foi recusado por ora). Troca de fuso não altera.
- Contador já iniciado na primeira abertura: relatado, não reproduzido.
- Antes de abril/2027: compilar com o SDK do iOS 27 (aviso ITMS-90725).
- Onda 6 (uso real por 1 a 2 semanas) e Onda 7 (marca no INPI, política de privacidade, loja, envio à revisão só com aprovação).

## Como trabalhar
- **Protótipo = o artefato** "Limiar: protótipo do app" (https://claude.ai/artifact/NyW1znDWftUSGzZ2dgPnqn, slug `b1f37208-feda-4730-9bda-5f688f6ea301`), sempre igual ao app. Fonte: `design/gerar.py` (nunca editar `design/project/`).
- Para atualizar: `python3 design/gerar.py` (imprime "96 45"), conferir JS (`new Function` no `<script>`), ver telas com `cd design && CHAVES=a,b ROTULO=x python3 prancha.py claro` (gera `/tmp/x-a.png`), `get_artifact` para a versão atual e `publish_files` (mode patch, `base_version`) com `project/Main.dc.html`, `project/canvas.json` e os quadros alterados. Dizer "atualizei o artefato", nunca "publiquei".
- Pranchas em PNG só quando ele pedir.
- Telas são prototipadas e aprovadas antes do código. Ele costuma testar o protótipo e aprovar por mensagem.
- **Antes de começar:** `git pull` (outro chat, o de design e marca, também envia commits).
- Compilar: GitHub Actions (`Compilar` no push em `main`). TestFlight: `gh api -X POST repos/LimiarI/limiar_IOS/actions/workflows/testflight.yml/dispatches -f ref=main` (autorizado depois que `Compilar` passar; avisar a versão). Não empurrar commit de app enquanto um TestFlight está em andamento. Se a fila cancelar por falta de máquina, disparar `build.yml` de novo por `workflow_dispatch`. Commits só de docs/protótipo levam `[skip ci]`.
- Subir `MARKETING_VERSION` em `project.yml` a cada versão. Não há Swift local: só o CI compila.

## Decisões
- Nome **Limiar**; bundle `app.limiar` (não mudar). iPhone, sem Mac. Repositório público por enquanto.
- Fontes: Sora só no nome "Limiar". Contadores do app (Início, Dias seguidos, Bons hábitos) ficam na fonte do sistema heavy/bold, como eram. O widget usa a fonte do sistema mais leve (decisão dele em 18/12: "só do widget, por ser pequeno"). Não trocar fonte de contador do app sem ele pedir.
- Identidade: Maré (claro por padrão); Portal e Aurora são temas. Botão SOS do Início e do widget: terracota `#C2452A` com texto branco (igual em todos os temas).
- Dados no aparelho primeiro, com cópia na conta (Supabase, sem criptografia de ponta a ponta); adulto; sem culpa (ver `CLAUDE.md`).
- Textos: "anotação", "vontade vencida", "dias seguidos", "O que quero mudar" (igual ao guia; "melhorar" foi descartado).
- Nome da pessoa: opcional; `saudacao` usa o nome inteiro se tiver até 12 caracteres, senão a primeira palavra; vazio no Modo discreto.
- Servidor com login obrigatório entra antes da primeira publicação (18/12). Depois: assinatura, Android e bloqueio de apps.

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
| 1.2.0 | Visual do protótipo: ícones do menu (Tabler), cores por significado, cartões com contorno e sombra, ponto âmbar no anel, carinhas em 5 tons, checks âmbar |
| 1.2.1 | Bons hábitos com ícones verdes, "Novo plano" menor, aviso flutuante arrastável para baixo ou para os lados |
| 1.2.2 | Widget: contador na fonte do sistema, mais leve, "N dias" na mesma linha e tamanho |
| 1.2.3 e 1.2.4 | Números do app (anel, Dias seguidos, Bons hábitos) de volta à fonte de antes; a Sora ficou só no nome |
| 1.2.5 | Ícone novo do app: onda-superfície com ponto pousado e reflexo; versões clara e escura (iOS 18+) |

## Detalhes técnicos que ajudam
- Dados em UserDefaults (`Dados` Codable); campos novos são opcionais. `Loja.avisar(...)` mostra a pílula e vibra.
- O widget pequeno só aceita um link; por isso a pílula SOS é um botão com ação (`Compartilhado/AbrirSOS.swift`, `AbrirSOSIntent`) que guarda o destino no grupo do app (`destinoPendente`); `RaizView.lerDestinoPendente()` lê ao abrir ou voltar ao primeiro plano.
- Cores: `App/Cores.swift` (inclui `sosBotao`, usada também pelo widget, e os tons por significado: verde, areia, recomeço, âmbar-tinta). Componentes novos em `App/Componentes.swift`: `Selo(tom:)` com `TomSelo`, `fundoCartao` (contorno e sombra, só no claro), `CheckMarca` (check âmbar), `Escala` (5 tons das carinhas).
- Menu: `App/IconesAba.swift` é gerado por `python3 design/gerar_icones_aba.py` (caminhos do Tabler convertidos em M, L, C, Z); não editar à mão. Ícone do app: `design/gerar_icone.py` (não editar os PNGs).
- Aviso flutuante: `RetornoView` (Retorno.swift), com arrasto para dispensar.
- Widget: `Widgets/LimiarWidgets.swift` (`Contador`). Transições: `PrincipalView` (Navegador.swift), `SOSView`, `RaizView`; `Surge` e `EncolheAoToque` em Componentes.swift; `MarVivo` em Formas.swift.
- Protótipo: regras de chaves em f-strings (nos buracos do template, `{{{{ x }}}}`; em strings comuns, `{{ x }}`). No protótipo, nomes aninhados como `info.total.on` não funcionam: usar nomes simples (`infoTotalOn`).
- Linguagem do chat: português, curto e direto (leitura no celular), em ondas (um objetivo, 2 a 4 passos, "pronto quando").

## Links
- Protótipo: https://claude.ai/artifact/NyW1znDWftUSGzZ2dgPnqn
- Identidade: https://claude.ai/artifact/SHfSRuLZ386kcjf6E6FAyR

## Onda 1, passo 3 (18/12/2026)
- Versão 1.2.6: `App/Sincronizar.swift` (ponte `Dados` <-> `DadosSync` e fila local em `Application Support/limiar-sync.json`), ligada ao `Loja` no `didSet` e no fim do `init`. Sem mudança visível. `Compilar` passou; TestFlight disparado.
- Falta o passo 4: teste dele no iPhone (dados abrem iguais, nada diferente).
- Workflow `manter-ativo.yml` pronto; só funciona depois dos segredos `SUPABASE_URL` e `SUPABASE_PUBLISHABLE_KEY` no GitHub.

## Decisão 18/12/2026: login do Google fica para depois
- Motivo: a conta Google criada para o app ainda não tem MFA e ele não tem certeza de manter acesso. Se perder, cria outra e faz a configuração nela.
- Segue sem o Google: telas de conta (com o botão do Google previsto), login Apple e e-mail, sincronização, exclusão de conta.
- Quando voltar: seguir as 3 partes (projeto e consentimento; credenciais Web e iOS; IDs no Supabase). Trocar a conta muda os Client IDs, então exige nova versão do app.
- Domínio ainda não existe: e-mail de envio (SMTP) e política de privacidade ficam para a onda 5.

## Onda 2 (18/12/2026): protótipo das telas de conta
- Artefato atualizado com 11 telas: Criar conta, Entrar com e-mail, Criar conta com e-mail, Código, Recuperar senha, Nova senha, Guardando dados, Sem internet, Conta (Ajustes), Sair, Excluir conta. Ajustes ganhou o grupo "Conta"; Boas-vindas agora leva a "Criar conta". `docs/fluxo.md` e "Mapa do fluxo" atualizados.
- Decisões de desenho a confirmar com ele: código de 6 números por e-mail (sem link, sem domínio de deep link); Sair remove os dados do aparelho (ficam na conta) para uma conta não misturar com outra; botão do Google presente, ligado só quando a configuração do Google existir.
- Falta: aprovação dele; depois onda 3 (login Apple e e-mail no código).

## Retorno dele sobre as telas de conta (18/12/2026)
- Aprovou as 3 decisões (código de 6 números, Sair remove dados do aparelho, Google no desenho e oculto até existir).
- Pediu: marca nova nas boas-vindas (o app também usa a marca antiga em `Logo`, em `BoasVindasView` e `Tranca`; só o ícone da tela inicial é o novo da 1.2.5), telas menos coladas no topo, tela de conta menos seca, logos reais da Apple e do Google (maiores), e mais telas depois do clique no provedor.
- Protótipo ajustado: `logo()` agora é a marca do ícone (onda, ponto âmbar e reflexo, sem o quadrado); "Criar conta" com marca, 3 motivos e botões grandes com logos reais; telas de formulário com ícone no alto; Apple/Google levam a "Guardando seus dados" e depois ao nome (conta nova) ou Início.
- **A fazer no app (código):** trocar `Logo` em `App/Formas.swift` para a marca nova (usada em boas-vindas, bloqueio e aviso de Ajustes) junto com as telas de conta. Os botões reais usam `SignInWithAppleButton` do sistema; o do Google usa o logo oficial multicolorido.
- Entre a escolha do provedor e "Guardando seus dados" o iPhone mostra a janela do sistema (Apple) ou do Google; essa janela não se desenha no protótipo.

## Textos das telas de conta e aceite dos termos (18/12/2026)
- Textos enxugados (tom profissional, sem explicar demais): "Entrar ou criar conta", "Guarde seu progresso e acesse de qualquer aparelho.", rodapé "Ao continuar, você concorda com os Termos de Uso e a Política de Privacidade."
- **Pendente de decisão dele: como provar o aceite.** Proposta: tabela `aceites` só de inserção (usuário, documento, versão, hash do texto, data do servidor, versão do app), função `registrar_aceite`, bloqueio da sincronização sem aceite da versão atual, textos versionados no repositório e publicados por GitHub Pages (sem domínio). Para os termos valerem como prova, o aceite precisa ser uma ação clara (caixa marcada ou tela de aceite) antes de criar a conta. Dados do app podem ser sensíveis (LGPD art. 11), então vale advogado revisar Termos e Política antes da loja. Retenção do comprovante após excluir conta: decidir com o advogado.

## Aceite no protótipo (18/12/2026)
- Artefato atualizado: caixa de aceite em "Entrar ou criar conta" (botões esmaecidos até marcar), telas Termos de Uso, Política de Privacidade e Termos atualizados, e linhas em Ajustes > Conta. Mapa do fluxo atualizado.
- Falta: aprovação dele. No servidor: migration `0002` com tabela `aceites` (só inserção, RLS), `registrar_aceite` e bloqueio de `enviar_itens` sem aceite da versão atual. Textos reais: rascunho para advogado revisar; publicar por GitHub Pages.

## Decisões sobre o aceite (18/12/2026)
- Aprovou a posição: caixa de aceite acima dos botões de conta. Texto da caixa continua "Li e concordo com os Termos de Uso e a Política de Privacidade"; "Aceite os termos para continuar." é só o aviso em âmbar que aparece abaixo da caixa ao tentar avançar sem marcar
- Textos reais dos Termos e da Política: **onda própria de documentação** (rascunho meu, revisão com advogado, publicação por GitHub Pages), antes do envio à loja. Os resumos do protótipo são provisórios.

## Onda 3, passo 1 (18/12/2026): servidor com aceite
- Escrita a migração `0002_aceites.sql` e o teste `aceites.sql`; `isolamento.sql` atualizado. Passaram em Postgres 16 local. **Falta ele rodar no Supabase** (SQL Editor: 0002, depois isolamento, depois aceites; esperado `isolamento ok` e `aceites ok`).
- Cliente de login no Core (`Autenticacao.swift`, testes em `AutenticacaoTests.swift`) enviado; aguardando `Compilar`. Ele disse ter rodado os 3 scripts no Supabase (18/12, 14:29); ele confirmou "tudo certo no BD" (14:30): 0002, isolamento e aceites passaram no Supabase real.
- Próximo: passo 2 (cliente de autenticação no Core, com testes) e passo 3 (telas e Sign in with Apple no app, versão 1.3.0).

## Onda 3, passo 3 (18/12) — telas de conta no app, versão 1.3.0
- Feito: `Core/Aceites.swift` (+ testes), `App/Configuracao.swift` (CI grava URL e chave pública dos secrets), `App/Conta.swift` (sessão no Keychain, Apple, e-mail), `App/ContaViews.swift` (todas as telas), novo `Logo` (marca do ícone), entitlement Sign in with Apple, version 1.3.0.
- Provisório até a onda 4: ver "Conta no app (1.3.0)" em `docs/fluxo.md`.
- Falta: `Compilar` passar; disparar TestFlight (autorizado) e ele testar: criar conta por e-mail (código de 6 dígitos), entrar, Apple, sair. Se o primeiro build reclamar de Sign in with Apple, ativar a capacidade no portal da Apple.
- Limite do envio de e-mail do Supabase padrão: só para membros da organização (testar com o e-mail dele).

### Teste da 1.3.0 no iPhone dele (18/12, 15:14–15:54)
- Apple: conta criada, e-mail privado da Apple, "Termos aceitos" com data do servidor; 2 linhas em `aceites` no Supabase. OK.
- E-mail: o modelo padrão do Supabase manda LINK (sem SMTP próprio não dá para editar o modelo). Contorno: abrir o link (a página não carrega, mas confirma) e entrar com e-mail e senha: funcionou.
- Pendências conhecidas: código de 6 dígitos e "Esqueci a senha" dependem de SMTP/domínio; e-mail longo da Apple quebra em duas linhas em Conta (arrumar na 1.4).
- Ainda não testado por ele: Sair e entrar de novo pela Apple (mesma conta).
## Onda 4 (próxima): sincronização
1. Servidor: migração 0003 (receber itens desde um cursor, `excluir_minha_conta`) + testes.
2. App: enviar e receber (fila já existe), migrar dados locais no primeiro login, "Guardando seus dados" real.
3. Excluir conta e Sair removendo dados do aparelho, no protótipo e no app; login obrigatório.

- Onda 4.1 pronta: `supabase/migrations/0003_excluir_conta.sql` + `testes/exclusao.sql` passaram no Postgres local. Receber itens usa a leitura da tabela `itens` (cursor `recebido_em`, com folga de 2 min e mesclagem idempotente). **Falta ele rodar no Supabase** (0003, depois `exclusao.sql`, esperado `exclusao ok`).
- Risco registrado: revogar o token da Apple na exclusão exige função de servidor com chave da Apple; decidir na onda de exclusão (antes da loja).

## Onda 4.2 (18/12): sincronização no app, versão 1.4.0
- Feito: `ServidorItens.swift` (+ testes) no Core; `Sincronizador`/`Loja.sincronizar` no app; gatilhos em `RaizView` (abrir, 3 s após mudança, login); "Guardando seus dados" real; Sair guarda antes e depois remove os dados do iPhone; Conta mostra última sincronização.
- Cuidados de projeto: comparação semântica do JSON (o servidor reescreve ordem/números) para não ficar recarimbando; aparelho novo adota a conta; troca de conta zera `enviados` e cursor.
- Testar (dele): 1) abrir Conta e ver "Última sincronização"; 2) conferir `itens` no Supabase; 3) Sair e entrar de novo: dados voltam; 4) Apagar tudo com conta apaga na conta também (cuidado).
- Falta (4.3): excluir conta (função `excluir_minha_conta` já no servidor; revogar token da Apple) e login obrigatório.

### Resultado da 1.4.0/1.4.1 (18/12, 16:51)
- Sincronização OK: 32 itens na conta; sair e entrar pela Apple devolve os dados (1.4.1). Na 1.4.0 o app abriu o guia sem baixar os dados (falha silenciosa; causa não confirmada) e ele concluiu o guia, que sobrescreveu guia/contador na conta; restaurado com o backup. 1.4.1 mostra o motivo e não abre o guia se falhar.
- Lição: nunca empurrar antes de uma primeira baixada bem-sucedida em aparelho que já tem dados de fábrica alterados; a 1.4.1 só segue se a sincronização terminar.
- 1.4.2: faixas brancas no topo e rodapé da tela de conta (fundo fora do `clipped` em `RaizView`).
