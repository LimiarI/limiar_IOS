# Supabase (banco do Limiar)

Só estrutura e regras; nenhum dado nem segredo. Projeto criado em 18/12/2026 (região São Paulo).

- `migrations/0001_itens.sql`: tabela de itens, regra de acesso por dono, envio com "o mais recente vence" (`enviar_itens`) e `ping()` para manter o projeto ativo. Rodar no SQL Editor.
- `testes/isolamento.sql`: prova que uma conta não vê nem altera o que é de outra, e que ninguém escreve direto na tabela. Termina em ROLLBACK. Esperado: `isolamento ok`.

Regras: RLS em toda tabela; escrita só pela função (o dono vem do login); a chave `service_role` e a senha do banco nunca entram no app nem neste repositório. A chave pública (publishable) pode ir no app.
