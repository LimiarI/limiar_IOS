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

## Ondas até a publicação (estado em 18/12/2026)
| Onda | O que | Estado |
| --- | --- | --- |
| 1 | Dados em itens, fila local, identificador do aparelho (`Sincronia`, `DadosSync`, `Sincronizar.swift`) | Pronta (1.2.6) |
| 2 | Telas de conta no protótipo | Pronta e aprovada por ele |
| 3 | Servidor (0001, 0002), login Apple e e-mail, aceite dos termos, manter ativo | Pronta (1.3.0); Google e SMTP/código por e-mail ficam para depois |
| 4.1 a 4.2 | Migração 0003, envio e recebimento, Sair com guarda | Pronta (1.4.0 a 1.4.2), testada por ele |
| 4.3 | 4.3a excluir conta no app (pronta, 1.5.0 a 1.5.2, falta teste dele); 4.3b revogar token da Apple; 4.3c login obrigatório | 4.3b e 4.3c próximas |
| 5 | Documentação: Termos, Política (GitHub Pages), LGPD, textos da loja, conta de demonstração, capturas, INPI | Pendente |
| 6 | Domínio, SMTP, código por e-mail, Google, backup diário, testes de isolamento no projeto real via CI | Pendente |
| 7 | Uso real e beta externo no TestFlight | Pendente |
| 8 | Envio à revisão, só com aprovação dele | Pendente |

Detalhes de projeto da sincronização:
- Itens: `guia`, `perfil`, `preferencias`, `boasLista`, `registro:<id>`, `plano:<id>`, `contagem:<hábito>` (início), `recaida:<hábito>|<ms>`, `humor:<dia>`, `dia:*`, `boa:*`, `marco:*` etc. (`DadosSync.swift`). Cada coisa que muda sozinha é um item, para dois aparelhos offline não apagarem o trabalho um do outro.
- Receber: leitura direta da tabela `itens` (regra de acesso por dono), em ordem de `recebido_em`, a partir de um cursor com folga de 2 minutos; mesclagem idempotente.
- Enviar: `rpc/enviar_itens`, em lotes de 200; o servidor só grava versões mais novas.
- O servidor reescreve o JSON (ordem das chaves, `1.0` vira `1`): a comparação é semântica (`Sincronia.iguais`), senão cada volta viraria "mudança" e dois aparelhos ficariam se recarimbando.
- Aparelho recém-instalado (só valores de fábrica) adota a conta inteira; quem já tem dados mescla pelo carimbo. Por isso nunca se envia antes de uma primeira baixada bem-sucedida na mesma rodada, e a tela "Guardando seus dados" só segue se a sincronização terminar (lição da 1.4.0: o guia concluído sobrescreveu guia e contador na conta).
- Sair: guarda tudo, remove os dados do aparelho sem gerar "apagado" para a conta e zera o estado local. Não existe mais "Apagar tudo": o único jeito de apagar é "Excluir conta e dados", que remove a conta e, por cascata, os itens.
- Exclusão da conta: função `excluir_minha_conta` (0003) apaga `auth.users`; itens somem em cascata; aceites ficam sem dono (`user_id` nulo, `usuario_ref` em hash). Falta revogar o token da Apple (Edge Function com chave `.p8` criada por ele; segredos só no Supabase).

## Contas e itens que só ele cria (o Claude guia passo a passo)
Nada de senha, `service_role`, chave `.p8` ou segredos no chat. Estado em 18/12/2026:
1. **Supabase:** feito (projeto `limiar`, São Paulo, MFA ligado). Falta um segundo Owner na organização.
2. **Apple Developer:** "Entrar com Apple" ativo para `app.limiar` e provedor Apple ligado no Supabase: feito. Falta, para excluir conta: chave `.p8` de "Sign in with Apple" (Keys), guardada só nos segredos do Supabase.
3. **GitHub:** `SUPABASE_URL` e `SUPABASE_PUBLISHABLE_KEY`: feito. Falta: repositório privado e chave pública para o backup diário.
4. **E-mail de envio (SMTP), domínio e páginas:** pendente (sem domínio ainda). Sem SMTP próprio o Supabase manda link, só entrega a membros da organização e não deixa editar os modelos.
5. **Google Cloud:** adiado (conta do app sem MFA); 3 partes quando voltar.
6. **App Store Connect (só na assinatura):** contrato de apps pagos e dados fiscais.

## Repositório: público agora, privado no fim
- Decisão (18/12): fica público até a versão final; depois é fechado.
- Fechar não apaga cópias: o histórico, clones e forks que já existirem continuam com o conteúdo. Por isso nada de segredo, chave privada, dado pessoal ou backup no repositório, desde já.
- **Compilação:** em repositório público o GitHub Actions é grátis. Em privado, o plano grátis dá 2.000 minutos por mês e o macOS gasta 10x. Uma compilação (~2 min) gasta uns 30 minutos da cota, então dá para umas 60 por mês (um TestFlight gasta o mesmo). Saídas: plano Pro (3.000 minutos), rodar os testes do `Core` em Linux (custa 1x) e compilar no macOS só quando o app muda, ou pagar o excedente.
- **Páginas públicas** (política de privacidade, suporte): em repositório privado o GitHub Pages exige plano pago. Alternativa: um repositório público pequeno só para as páginas, sem código do app.

## Aceite dos termos no servidor (18/12/2026)
- `termos_vigentes` (público): versão e hash de cada documento. `aceites`: só cresce (sem update nem delete pelo app), com data do servidor, versão, hash, versão do app, plataforma, aparelho, IP e navegador. `registrar_aceite` só aceita a versão e o hash vigentes. `enviar_itens` exige o aceite vigente.
- Conta excluída: `user_id` fica nulo e `usuario_ref` (hash do id) permite provar o aceite depois sem identificar a pessoa. Prazo de guarda e uso do IP: decidir com o advogado.
- Migração `supabase/migrations/0002_aceites.sql`; testes `supabase/testes/isolamento.sql` e `aceites.sql` (passaram em Postgres 16 local).
