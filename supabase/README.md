# Supabase (banco do Limiar)

Só estrutura e regras; nenhum dado nem segredo. Projeto criado em 18/12/2026 (região São Paulo).

- `migrations/0001_itens.sql`: tabela de itens, regra de acesso por dono, envio com "o mais recente vence" (`enviar_itens`) e `ping()` para manter o projeto ativo. Rodar no SQL Editor.
- `migrations/0002_aceites.sql` e `0003_excluir_conta.sql`: ver abaixo.
- `testes/isolamento.sql`: prova que uma conta não vê nem altera o que é de outra, e que ninguém escreve direto na tabela. Termina em ROLLBACK. Esperado: `isolamento ok`.

Regras: RLS em toda tabela; escrita só pela função (o dono vem do login); a chave `service_role` e a senha do banco nunca entram no app nem neste repositório. A chave pública (publishable) pode ir no app.

## Migração 0002 (aceite dos termos)
1. SQL Editor > colar `migrations/0002_aceites.sql` > Run (depois da 0001).
2. Colar `testes/isolamento.sql` > Run: deve mostrar `isolamento ok`.
3. Colar `testes/aceites.sql` > Run: deve mostrar `aceites ok`.
Os dois testes terminam em ROLLBACK e não deixam nada no banco.
- Sem aceite da versão vigente, `enviar_itens` recusa o envio (erro `42501`).
- `termos_vigentes` guarda a versão e o hash do texto de cada documento (hoje: rascunho `0`; trocar na onda de documentação).

## Migração 0003 (exclusão de conta)
No SQL Editor, nesta ordem: `migrations/0003_excluir_conta.sql`, depois `testes/exclusao.sql` (esperado: `exclusao ok`).
Receber itens não precisa de função: o app lê a tabela `itens` com a chave pública e o login da pessoa.
Pendente para a exclusão completa: revogar o token da Apple (exige função do servidor com chave da Apple; ver RETOMADA).

## Migração 0004 (itens cifrados)
**Rodar antes de instalar a 1.6** (o app chama as duas funções novas). No SQL Editor, nesta ordem: `migrations/0004_cifrados.sql`, depois `testes/cifrados.sql` (esperado: `cifrados ok`). Não apaga nada: o app migra a conta sozinho e só então pede `limpar_itens_legiveis`.

## Testar no Postgres 16 local (a rede do Claude não alcança o Supabase)
Criar um banco, rodar um stub com os roles `anon` e `authenticated`, o esquema `auth`, `auth.users` (id, instance_id, aud, role, email) e `auth.uid()` lendo `request.jwt.claims`; depois as migrações em ordem e os testes (`isolamento`, `aceites`, `exclusao`) com `ON_ERROR_STOP=1`. Todos terminam em ROLLBACK. Usar `{}` e não string vazia em `request.jwt.claims` no stub.

Status: 0001, 0002 e 0003 e os três testes passaram no projeto real em 18/12/2026.
