-- Limiar, migração 0004: itens cifrados no aparelho (ver docs/criptografia.md).
-- Rodar uma vez no SQL Editor do Supabase, depois de a versão 1.6 estar no aparelho.
-- A tabela e a função enviar_itens não mudam: `chave` passa a ser um identificador opaco
-- (64 caracteres hexadecimais) e `valor` passa a ser o envelope {v, n, c}. A única chave legível
-- é "cofre", o item-verificador (um texto cifrado fixo: não revela nada).

-- 1. Depois de enviar tudo cifrado, o aparelho pede para apagar o que ainda estiver legível.
create or replace function public.limpar_itens_legiveis()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user uuid := auth.uid();
  v_n    integer;
begin
  if v_user is null then
    raise exception 'sem login' using errcode = '28000';
  end if;
  delete from public.itens
   where user_id = v_user
     and chave <> 'cofre'
     and chave !~ '^[0-9a-f]{64}$';
  get diagnostics v_n = row_count;
  return v_n;
end;
$$;

revoke all on function public.limpar_itens_legiveis() from public, anon;
grant execute on function public.limpar_itens_legiveis() to authenticated;

-- 2. "Começar de novo": quem perdeu a chave não consegue abrir os dados; apaga todos os itens
--    da própria conta (a conta e o login continuam).
create or replace function public.recomecar_conta()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user uuid := auth.uid();
  v_n    integer;
begin
  if v_user is null then
    raise exception 'sem login' using errcode = '28000';
  end if;
  delete from public.itens where user_id = v_user;
  get diagnostics v_n = row_count;
  return v_n;
end;
$$;

revoke all on function public.recomecar_conta() from public, anon;
grant execute on function public.recomecar_conta() to authenticated;
