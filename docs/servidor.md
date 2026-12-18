# Servidor, conta e sincronização (plano de 18/12/2026)

Resumo: a primeira publicação já sai com conta e servidor. Nada de versão só local.

## Decisões
| Tema | Decisão |
| --- | --- |
| Fornecedor | Supabase, plano grátis no lançamento; Pro ao chegar em ~300 MB de banco, ~1.000 usuários ativos ou primeiros assinantes |
| Login | Obrigatório: Apple, Google e e-mail. Excluir conta dentro do app |
| Criptografia | Sem ponta a ponta (risco de perder dados). TLS e criptografia em repouso do Supabase |
| Segurança | RLS em toda tabela (só o dono lê e grava), sem `service_role` no app, teste de que uma conta não vê a outra |
| Offline | Tudo grava no aparelho na hora; fila envia quando há internet; sem aviso de erro; só o primeiro acesso exige internet |
| Dados atuais | Sobem para a conta no primeiro login |
| Plano grátis | Pausa após 1 semana sem uso e não faz backup: workflow que mantém ativo e backup diário próprio |
| Assinatura | Mensal e anual, depois do servidor (`docs/ideias.md`) |
| Android | Trilha à parte, mesmo servidor e mesmo formato de itens |

## Como os dados viajam
- O app guarda tudo em `Dados` (como hoje). A cada mudança, um retrato de `Dados` vira **itens**: chave estável + valor em JSON + data da mudança + aparelho. Exemplos de chave: `registro:<id>`, `plano:<id>`, `humor:2026-12-18`, `config`.
- Itens novos ou alterados entram numa **fila**. Com internet, a fila sobe ao servidor e o app baixa o que veio de outros aparelhos.
- **Conflito:** vence a alteração mais recente; no empate, desempate fixo (aparelho, depois valor), para todos chegarem ao mesmo resultado. Apagar deixa uma marca para chegar aos outros aparelhos.
- **Contador:** não sobe como número. O início e as recaídas (cada uma é um registro com identificador) são juntos, em qualquer ordem, e o contador é refeito. Assim o total acumulado nunca diminui, mesmo com dois aparelhos offline.
- Widget e lembretes continuam lendo o aparelho.
- No servidor: uma tabela de itens (dono, chave, valor, data, aparelho, apagado) com RLS por dono. Mais uma tabela `saude` e a função `ping()` para o "manter ativo".

## Ondas até a publicação
**Onda 1 de 7: dados prontos para sincronizar (sem tela, sem servidor).**
1. Motor no `Core` com testes (feito em 18/12; testes e compilação passaram no CI).
2. Mapear `Dados` em itens e voltar (com chaves ordenadas no JSON) e refazer o contador pelas recaídas (feito em 18/12, `DadosSync.swift`, testes passando no CI).
3. Ligar à `Loja`: registrar a cada mudança, guardar a fila e um identificador do aparelho.
4. Conferir que os dados atuais abrem iguais (ida e volta).
Pronto quando: testes e compilação passam e, no seu iPhone, tudo está igual (teste seu).

**Onda 2 de 7: telas de conta (protótipo antes do código).**
1. Entrar (Apple, Google, e-mail) e Criar conta; primeiro acesso sem internet.
2. Recuperar senha; Ajustes > Conta (e-mail, sair, excluir conta, última sincronização).
3. Atualizar fluxo, conexões e "Mapa do fluxo" do protótipo.
Pronto quando: você aprova no protótipo.

**Onda 3 de 7: servidor e login.**
1. Projeto Supabase, tabelas, RLS e testes de isolamento entre contas. Projeto criado em 18/12 (São Paulo); esquema e teste em `supabase/` (testados num Postgres local; migração 0001 e teste de isolamento rodados no Supabase em 18/12, os dois com sucesso, segundo ele; tabelas `itens` e `saude` visíveis no painel).
2. Login com Apple, Google e e-mail no app (telas da onda 2).
3. Manter ativo (agendado no GitHub, a cada 3 dias, chama `ping()`) e backup diário (age, repositório privado).
Pronto quando: duas contas de teste não enxergam os dados uma da outra e o login funciona no seu iPhone (teste seu).

**Onda 4 de 7: sincronização, migração e exclusão.**
1. Enviar a fila e baixar mudanças (ao abrir, ao voltar a internet e depois de cada registro).
2. Subir os dados atuais no primeiro login.
3. Excluir conta (servidor e aparelho; revogar o token da Apple).
Pronto quando: dois aparelhos se encontram sem perder nada, inclusive após uso em modo avião (teste seu).

**Onda 5 de 7: política e loja.** Política de privacidade (URL pública), LGPD e texto da loja sem "dados só no aparelho", conta de demonstração para a revisão da Apple, capturas e INPI (`docs/loja.md`).

**Onda 6 de 7: uso real e beta externo** no TestFlight, já com servidor.

**Onda 7 de 7: envio à revisão**, só com a sua aprovação.

Depois: assinatura, Android, avisos pontuais de avanço.

## Contas e itens que só você cria (eu guio passo a passo)
Pode começar já, em paralelo às ondas 1 e 2. Nada de senha, `service_role` ou chaves secretas no chat.
1. **Supabase:** conta e projeto "limiar" na região de São Paulo. Pode me passar só o endereço do projeto e a chave pública (publishable/anon), que é pública por desenho.
2. **E-mail de envio:** o e-mail padrão do Supabase serve só para testes; para confirmar conta e recuperar senha em produção precisa de envio próprio (SMTP), com domínio.
3. **Domínio e páginas:** endereço para política de privacidade e suporte.
4. **Apple Developer:** ativar "Entrar com Apple" no identificador `app.limiar`.
5. **Google Cloud:** tela de consentimento e clientes de login (iOS e web).
6. **GitHub:** segredos do repositório (endereço do banco para o backup, chave pública do backup) e um repositório privado para os backups.
7. **App Store Connect (só na assinatura):** contrato de apps pagos e dados fiscais.

## Repositório: público agora, privado no fim
- Decisão (18/12): fica público até a versão final; depois é fechado.
- Fechar não apaga cópias: o histórico, clones e forks que já existirem continuam com o conteúdo. Por isso nada de segredo, chave privada, dado pessoal ou backup no repositório, desde já.
- **Compilação:** em repositório público o GitHub Actions é grátis. Em privado, o plano grátis dá 2.000 minutos por mês e o macOS gasta 10x. Uma compilação (~2 min) gasta uns 30 minutos da cota, então dá para umas 60 por mês (um TestFlight gasta o mesmo). Saídas: plano Pro (3.000 minutos), rodar os testes do `Core` em Linux (custa 1x) e compilar no macOS só quando o app muda, ou pagar o excedente.
- **Páginas públicas** (política de privacidade, suporte): em repositório privado o GitHub Pages exige plano pago. Alternativa: um repositório público pequeno só para as páginas, sem código do app.

## Aceite dos termos no servidor (18/12/2026)
- `termos_vigentes` (público): versão e hash de cada documento. `aceites`: só cresce (sem update nem delete pelo app), com data do servidor, versão, hash, versão do app, plataforma, aparelho, IP e navegador. `registrar_aceite` só aceita a versão e o hash vigentes. `enviar_itens` exige o aceite vigente.
- Conta excluída: `user_id` fica nulo e `usuario_ref` (hash do id) permite provar o aceite depois sem identificar a pessoa. Prazo de guarda e uso do IP: decidir com o advogado.
- Migração `supabase/migrations/0002_aceites.sql`; testes `supabase/testes/isolamento.sql` e `aceites.sql` (passaram em Postgres 16 local).
