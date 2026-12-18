-- Limiar, migração 0003: exclusão da própria conta.
-- Apaga o login (auth.users). Os itens somem junto (on delete cascade). A prova do aceite fica,
-- sem ligação com a conta (aceites.user_id vira nulo; ver 0002).
-- Receber itens não precisa de função nova: o app lê a tabela `itens` (só as linhas do dono, pela regra de acesso).

create or replace function public.excluir_minha_conta()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user uuid := auth.uid();
begin
  if v_user is null then
    raise exception 'sem login' using errcode = '28000';
  end if;
  delete from auth.users where id = v_user;
end;
$$;

revoke all on function public.excluir_minha_conta() from public, anon;
grant execute on function public.excluir_minha_conta() to authenticated;
