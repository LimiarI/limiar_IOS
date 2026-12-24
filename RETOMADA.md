# Retomada

Atualizado em 22/12/2026. App na **1.5.4** no TestFlight (1.5.3: confete e "Próxima meta"; 1.5.4: login obrigatório); conta e sincronização funcionando no iPhone dele. A 1.5.0 a 1.5.2 ainda não foram testadas por ele.

## Situação
- **Pronto e testado por ele no iPhone:** login com Apple, login com e-mail (pelo link de confirmação), aceite dos termos com prova no servidor, sincronização (enviar, baixar, sair e entrar de novo devolve os dados).
- **Excluir conta (e-mail) testado por ele no projeto real (22/12):** depois da exclusão, `usuarios` = 0, `itens` = 0 e `aceites` = `aceites_sem_dono`. Falta testar com Apple (depende da 4.3b).
- **Última versão (testar):** 1.5.4 (1.5.2 em diante: ver Histórico). Falta ele conferir no iPhone (pedir backup antes, Meus dados > Exportar): faixa branca do rodapé nas Boas-vindas, Voltar do guia já logado, "Usar outra conta" e "Excluir conta e dados". Depois da exclusão, ele roda o SQL de contagem no Supabase (usuários e itens em 0; aceites = aceites sem dono).
- **Servidor (Supabase, projeto `limiar`, São Paulo, plano grátis):** migrações 0001, 0002 e 0003 rodadas e testadas no projeto real por ele. Workflow `manter-ativo.yml` rodando. Segredos no GitHub: `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY` (o CI grava `App/Configuracao.swift` antes de compilar; o repositório guarda esse arquivo vazio).
- **Há mais de um chat mexendo no repositório** (este, de produto, e um de design e marca). Sempre `git pull` antes de começar e antes de subir versão.

## Próximos passos (ordem)
1. **Onda 4.3: excluir conta** (em andamento). **4.3a feita** (1.5.0 a 1.5.2): Ajustes em 3 grupos, "Excluir conta e dados" (único jeito de apagar), `rpc/excluir_minha_conta`, "Usar outra conta" nas Boas-vindas; falta ele testar no iPhone. Faltam 4.3b e 4.3c.
   - a) Feita: linha "Excluir conta e dados" em Ajustes > Conta, tela `excluirconta` do protótipo, `rpc/excluir_minha_conta`, sair, `Loja.limparAparelho()`, volta às Boas-vindas. Texto: "Sua conta e seus registros serão apagados, também deste iPhone. Esta ação é permanente."
   - b) Revogar o token da Apple (exigência da Apple para quem entra com Apple). Precisa de função de servidor (Supabase Edge Function) com chave `.p8` de "Sign in with Apple" criada por ele no portal da Apple; segredos só no Supabase. O app mandaria o `authorizationCode` na exclusão. Antes do envio à loja; guiar passo a passo e nunca receber a chave no chat.
   - c) Login obrigatório para todos (hoje é opcional para quem já usava o app; Ajustes > Conta > Entrar). **Feita na 1.5.4 (22/12, aprovada por ele; falta teste no iPhone):** `RaizView.abrirPortao` (`contaDisponivel`, sem sessão, com dados, fora de sair/excluir) mostra `ContaFlow(voltar: nil, obrigatorio: true)`; `portao` fica aberto até o "Guardando seus dados" terminar (senão abriria o app assim que a sessão nasce e pularia o baixar antes de enviar). `Conta.encerrando` evita o portão piscar entre Sair/Excluir e a limpeza do aparelho. Decisão: sem botão de apagar no portão (um botão só); quem não quer conta apaga o app.
2. **Onda de documentação:** Termos de Uso e Política de Privacidade reais (rascunho do Claude, revisão de advogado, GitHub Pages, trocar `termos_vigentes` para a versão 1 com hash real e atualizar `Core/Aceites.swift`), LGPD (dados sensíveis, art. 11), retenção do aceite após excluir conta, uso do IP.
3. **Domínio e e-mail:** domínio, SMTP próprio, modelos de e-mail com código de 6 dígitos (o app já espera código; hoje o Supabase manda link) e "Esqueci a senha" funcionando.
4. **Google:** login do Google fica para depois (a conta Google do app ainda sem MFA). Quando voltar: projeto e consentimento, clientes Web e iOS, IDs no Supabase, `Configuracao.googleAtivo = true`; troca de conta muda os Client IDs e exige nova versão.
5. **Backup diário** criptografado (age) para repositório privado (ainda não existe); testes de isolamento no projeto real via GitHub Actions.
6. **Loja e envio:** `docs/loja.md` (texto sem "dados só no aparelho", política, capturas, INPI, conta de demonstração para a revisão da Apple); beta externo; envio à revisão só com aprovação dele.
7. **Depois:** assinatura (StoreKit 2), Android, avisos de avanço (`docs/ideias.md`), SDK do iOS 27 antes de abril/2027 (ITMS-90725).

## Pausa para reorganizar (22/12/2026)
Ele pediu pausa para juntar ideias novas (detalhes em `docs/ideias.md`, "Ideias de 22/12/2026"). **Decidido em 22/12: uma versão grande só (1.6.0), com um teste dele no final, já com a criptografia.** Fazemos por ondas (cada uma compila no CI), mas ele só testa no fim; TestFlight sai quando o conjunto estiver pronto. Ordem:
**Estado em 22/12 (tarde):** já no código e compilando no CI (sem TestFlight, será a 1.6.0): Onda A (Boas-vindas sem backup, "+" em Planos, frase na recaída), tela única Conta e dados, marcos zerando com a contagem, traço 1,5 nos ícones do menu. Só protótipo, sem código: Diário e Momentos (Onda D; ele achou o Diário seco e o Calendário carregado, ajustes propostos), criptografia, 4.3b.
1. **Onda A:** sem "Já tenho um backup" nas Boas-vindas, "Novo plano" em botão flutuante "+", frase na hora da recaída; mais o endurecimento barato (E0). Protótipo primeiro.
2. **Onda D, Diário e Momentos (puxada para a versão grande em 22/12, antes da criptografia):** Diário só com anotações livres; recaída e vitória guardam um Momento ("Como foi?") que vai para Calendário (blocos separados), Padrões e SOS. Protótipo pronto, aguarda aprovação.
3. **Onda B, Ajustes reorganizado:** juntar "Minha conta" e "Meus dados" numa tela só ("Conta e dados"), revisando cada opção e tirando o que não faz mais sentido (proposta em conversa, aguarda aprovação dele). A chave de recuperação entra nessa tela.
4. **Criptografia (E1 a E3):** `docs/criptografia.md`. Feita completa, com chave de recuperação, pensando no Android futuro. A chave fica no Keychain (iCloud) / Block Store, não no método de login; todos os logins valem. Tela de digitar a chave só aparece se a conta já tem dados e o aparelho não tem a chave. Backup (Meus dados > Exportar) antes do E3, que migra as contas de teste. Falta confirmar: ligada por padrão e antes da loja (assumido que sim).
5. **4.3b** (revogar token da Apple): obrigatória antes da loja; ele cria a chave `.p8`.
6. **Teste grande único** (1.5.0 a 1.6.0, com backup antes): faixa branca nas Boas-vindas, Voltar do guia logado, "Usar outra conta", confete uma vez por meta, portão do login, exclusão com Apple, mais tudo da criptografia (aparelho novo, chave errada, sair e entrar, "Começar de novo"). Ele já testou excluir conta, criar de novo e importar backup (ok).
7. Depois: convite do widget, documentação (Termos e Política reais). **Parados por ora (decisão dele):** aviso 1 h depois da recaída. **Em debate:** como segurar o impulso que não chega ao SOS.
Decisões pendentes dele: anel por meta (com "faltam X") ou outro; desenho do Diário; Ajustes reorganizado (Onda B).

## Revisão do fluxo de conta (18/12/2026, após 1.5.1)
Corrigido na 1.5.2: "Apagar tudo" removido (um botão só: **Excluir conta e dados**, Ajustes > Conta); Boas-vindas já logado com "Usar outra conta" (antes a pessoa ficava presa: os Ajustes só existem depois do guia); Sair e Excluir agora esquecem o aceite e o "Entrou com" da conta anterior e o som desligado; protótipo de Boas-vindas igualado ao app.
Em aberto (ordem de importância):
1. **Login obrigatório (4.3c):** quem tem dados e nenhuma conta ainda entra no app sem login, inclusive por "Já tenho um backup". Sem conta, também não há como apagar os dados (o "Apagar tudo" saiu). Resolver juntos: tela de entrada obrigatória ao abrir sem sessão, com os dados do aparelho subindo para a conta.
2. **Revogar token da Apple (4.3b):** a exclusão apaga a conta, mas a Apple ainda lista o app em "Entrar com Apple". Obrigatório antes da loja.
3. Conta apagada em outro aparelho: a sessão daqui expira e os dados ficam no aparelho; com 4.3c, o app pede login de novo.
4. Textos de Termos e Política ainda provisórios e a Política precisa dizer que o registro do aceite fica sem dono após excluir.

## Pendências e pontos em aberto
- **Falha da 1.4.0 sem causa confirmada:** ao entrar pela Apple depois de Sair, o app abriu o guia sem baixar os dados. A 1.4.1 mostra o motivo e só segue se a sincronização terminar; funcionou na 1.4.1. Se voltar a falhar, a tela mostra o texto do erro.
- Contador: guarda só a data de início; relógio mexido à mão altera o tempo. Contador já iniciado na primeira abertura: relatado, não reproduzido.
- Decisões de produto em aberto (auditoria de 18/12): Planos ocupa uma aba e só serve ao SOS; Dias seguidos só abre pela chama; Progresso tem duas entradas; Padrões só abre pelo Diário. Não mexer em fluxo junto com visual.
- Licenças: linha "Licenças" em Ajustes com o aviso MIT do Tabler (`docs/licencas.md`); cria tela, então atualizar fluxo, conexões e Mapa do fluxo antes.
- Padronizar ícones das outras telas (missões, Calendário, selos) depois de ele validar o menu.
- Trilha do som: hoje só a chuva; escolha de trilha fica para depois (`design/som/trilhas.py`).
- Loja: nome "Limiar: Mudança de Hábitos" e subtítulo "Sua pausa antes de agir" (editar no App Store Connect); palavras-chave e descrição em rascunho.
- Conta no protótipo vs app: "Preparando sua conta" virou "Guardando seus dados" (igual ao protótipo); "Termos atualizados" e "Ler texto completo" ainda não existem no app; resumos de Termos e Política são provisórios.

## Como trabalhar
- **Protótipo = o artefato** "Limiar: protótipo do app" (https://claude.ai/artifact/NyW1znDWftUSGzZ2dgPnqn, slug `b1f37208-feda-4730-9bda-5f688f6ea301`), sempre igual ao app. Fonte: `design/gerar.py` (nunca editar `design/project/`).
- Para atualizar: `python3 design/gerar.py` (imprime número de quadros e telas), conferir JS (`new Function` no `<script>`), ver telas com `cd design && CHAVES=a,b ROTULO=x python3 prancha.py claro` (gera `/tmp/x-a.png`), `get_artifact` para a versão atual e `publish_files` (mode patch, `base_version`) com `project/Main.dc.html`, `project/canvas.json` e os quadros alterados. Dizer "atualizei o artefato", nunca "publiquei". Pranchas em PNG só quando ele pedir.
- Telas são prototipadas e aprovadas antes do código.
- Compilar: GitHub Actions (`Compilar` no push em `main`; a fila do macOS leva 5 a 8 min e a compilação uns 4). TestFlight: `gh api -X POST repos/LimiarI/limiar_IOS/actions/workflows/testflight.yml/dispatches -f ref=main` (autorizado depois que `Compilar` passar; avisar a versão). Se a fila cancelar, disparar `build.yml` de novo por `workflow_dispatch`. Commits só de docs/protótipo levam `[skip ci]`.
- Subir `MARKETING_VERSION` em `project.yml` a cada versão. Não há Swift local: só o CI compila (erros só aparecem lá; o Core é compilado junto com o app, então não usar `import LimiarCore` em arquivos do `App/`).
- Servidor: a rede do Claude não alcança o Supabase. SQL novo: testar num Postgres 16 local (stub de `auth` e roles `anon`/`authenticated`, ver `supabase/README.md`), depois ele roda no SQL Editor e relata o resultado.
- Segurança: nunca pedir nem receber senha, `service_role`, chave `.p8`, segredo do Google ou senha do banco no chat; só URL do projeto e chave pública. Segredos só no GitHub ou no Supabase.
- Ele quer ondas curtas, resposta curta (celular), português. Não afirmar que algo funciona no iPhone sem o teste dele.
- Antes de ele testar algo que mexe nos dados, pedir backup (Meus dados > Exportar). Foi o backup que desfez o estrago da 1.4.0 (guia concluído sobrescreveu guia e contador na conta).

## Decisões
- Nome **Limiar**; bundle `app.limiar` (não mudar). iPhone, sem Mac. Repositório público até a versão final, depois fechado.
- Primeira publicação já sai com conta e servidor (sem versão só local). Login Apple e e-mail; Google depois. Sem criptografia de ponta a ponta. RLS em toda tabela; `service_role` nunca no app. Plano grátis do Supabase no lançamento.
- Sincronização: dados no aparelho primeiro; itens com "o mais recente vence"; comparação semântica do JSON (o servidor reescreve a ordem das chaves e os números); aparelho recém-instalado adota a conta; trocar de conta zera `enviados` e cursor. Sair guarda tudo antes e depois remove os dados do iPhone. Não existe "Apagar tudo": o único jeito de apagar é "Excluir conta e dados" (apaga a conta, os itens por cascata e o aparelho).
- Fontes: Sora só no nome "Limiar"; contadores do app na fonte do sistema; widget mais leve. Não trocar sem ele pedir.
- Identidade: Maré (claro por padrão); Portal e Aurora são temas. Botão SOS terracota `#C2452A`. Logo do app e do protótipo: a marca do ícone (onda, ponto âmbar, reflexo).
- Textos: "anotação", "vontade vencida", "dias seguidos", "O que quero mudar". Nome da pessoa opcional (`saudacao`).
- Aceite: caixa "Li e concordo com os Termos de Uso e a Política de Privacidade" acima dos botões; "Aceite os termos para continuar." é só o aviso âmbar. Termos reais: onda própria.

## Histórico de versões
| Versão | O que entrou |
| --- | --- |
| 0.1 a 0.9 | Base, guia, contador, SOS, registro, diário, padrões, planos, bons hábitos, ofensiva, temas, lembretes, widgets, Respirar, calendário, escala de metas |
| 1.0.x | Retorno ao usuário, antes e depois no SOS, pensamento e resposta, resumo de 7 dias, textos revistos |
| 1.1.0 a 1.1.18 | Contexto do momento, avisos nos horários difíceis, revisão semanal, Exportar/Importar, SOS enxuto, widget novo, som de chuva, Meus dados, planos em lista nativa, transições, botão SOS terracota, Calendário reorganizado |
| 1.2.0 a 1.2.5 | Visual novo (menu Tabler, cores por significado, cartões, carinhas em 5 tons), fontes ajustadas, ícone novo do app |
| 1.2.6 | Fila de sincronização local (sem mudança visível) |
| 1.3.0 | Conta: Apple e e-mail, aceite dos termos, logo novo, Sign in with Apple |
| 1.4.0 a 1.4.2 | Sincronização com a conta, Sair com guarda e limpeza do aparelho, motivo visível de falha, fundo da área segura, e-mail longo em Conta |
| 1.5.0 | Excluir conta (4.3a), Ajustes em 3 grupos, texto "Esta ação é permanente." |
| 1.5.1 | Faixa branca no rodapé das telas com o mar (corte não cobria a área segura de baixo); Voltar do guia, já logado, volta às Boas-vindas (não à tela de conta) |
| 1.5.2 | Um botão só para apagar (Excluir conta e dados), Boas-vindas já logado com Usar outra conta, Sair/Excluir esquecem aceite e provedor |
| 1.5.3 | Confete cai uma vez por meta e some sozinho (desenho novo); "Próxima meta" com P maiúsculo |
| 1.5.4 | Login obrigatório (4.3c): sem sessão e com dados, o app só abre pela tela "Entre na sua conta" |

## Detalhes técnicos que ajudam
- Dados em UserDefaults (`Dados` Codable); campos novos são opcionais. `Loja.avisar(...)` mostra a pílula e vibra.
- **Conta e servidor:** `App/Conta.swift` (sessão no Keychain, login Apple, e-mail, aceite), `App/ContaViews.swift` (telas, `ContaFlow`, `MinhaContaView`), `App/Configuracao.swift` (URL e chave pública; o CI preenche), `App/Sincronizar.swift` (ponte `Dados` <-> `DadosSync` e fila em `Application Support/limiar-sync.json`), `Loja.sincronizar(conta:)` em `App/Dados.swift`. Core: `Autenticacao.swift` (Supabase Auth por REST, sem biblioteca de terceiros), `Aceites.swift`, `ServidorItens.swift`, `Sincronia.swift`, `DadosSync.swift`.
- Gatilhos de sincronização (`RaizView`): app volta ao primeiro plano, 3 s depois de mudar `loja.dados`, e quando a sessão muda.
- Servidor: `supabase/` (migrações e testes; `README.md` diz a ordem e o resultado esperado).
- O widget pequeno só aceita um link; a pílula SOS é um botão com ação (`Compartilhado/AbrirSOS.swift`) que guarda o destino no grupo do app; `RaizView.lerDestinoPendente()` lê ao abrir.
- Cores: `App/Cores.swift`. Componentes: `App/Componentes.swift` (`Selo`, `fundoCartao`, `CheckMarca`, `Escala`). Menu: `App/IconesAba.swift` é gerado por `design/gerar_icones_aba.py`. Ícone do app: `design/gerar_icone.py`.
- Protótipo: nos buracos do template de f-strings `{{{{ x }}}}`; em strings comuns `{{ x }}`; sem barra invertida dentro de f-string; nomes aninhados não funcionam (usar nomes simples).

## Links
- Protótipo: https://claude.ai/artifact/NyW1znDWftUSGzZ2dgPnqn
- Identidade: https://claude.ai/artifact/SHfSRuLZ386kcjf6E6FAyR


## Estado em 22/12 (noite)
- Onda D em código (compilando no CI, sem teste no iPhone): Diário só com anotações livres (Para começar, Há um mês, faixa de 7 dias), recaída/vitória viram Momentos ("Como foi?", fora do Diário), Calendário mais leve (Momentos e Anotações separados), Padrões e "Seus últimos 7 dias" agora no Progresso.
- Próximo: protótipo da criptografia (3 telas), depois E1 a E3, 4.3b e o teste grande (1.6.0).
- 22/12: protótipo da chave de recuperação (3 telas: "Guarde sua chave", "Chave de recuperação" em Conta e dados, "Digitar a chave" em aparelho novo) e "Seus últimos 7 dias" no Progresso, no artefato; chave de 12 palavras (decidido por ele: palavras são mais fáceis de memorizar), lembrete em Sair/Excluir e linha "Guardar" em Conta e dados; cripto ligada por padrão (confirmado em 22/12); aguardando ok final antes de E1.
- 22/12: protótipo da chave APROVADO (12 palavras numeradas "1." a "12."). Próximo: E1 (núcleo de criptografia + testes), depois E2 e E3 (backup antes).
- 22/12: E1 em código (Core/Cofre.swift, ListaDePalavras.swift, CofreTests): chave de 128 bits = 12 palavras (BIP-39 pt), HKDF para mestra/valores/nomes, AES-256-GCM com id do item como dado autenticado, id opaco por HMAC, cadeado `cofre`. Vetores fixos calculados em Python. Nada ligado ao app ainda (E2 e E3).
- 22/12: E2 em código (App/ChaveRecuperacao.swift): Keychain sincronizável, GuardaChave, telas Guarde/Chave/Digitar, lembretes em Sair/Excluir. Falta a E3: criar a chave no 1º uso, cadeado `cofre`, cifrar/decifrar no sync, migração 0004 e mostrar a tela de digitar quando a conta já tem dados.
- 22/12: E3 em código: Core/CifraSync.swift (+ testes), migração 0004 (`limpar_itens_legiveis`, `recomecar_conta`; testada em Postgres 16 local), `Loja.sincronizar` cifrando, telas de chave ligadas. FALTA: ele rodar a 0004 no SQL Editor (antes do TestFlight), fazer o backup (feito em 24/12) e o teste grande.
- 24/12: versão 1.6.0 (A + Conta e dados + marcos + Onda D + criptografia). 4.3b fica para a 1.6.1. Ele precisa rodar a 0004 antes de instalar.
- 24/12: 1.6.0 no TestFlight; ele abriu e viu a chave. Teste grande e 4.3b (token da Apple, `.p8`) ADIADOS por ele; seguir com as próximas versões e voltar a isso depois. Antes de qualquer teste dele: ver `Estado` e a lista do teste grande acima.
