-- Limiar, migração 0001: itens sincronizados, envio com "o mais recente vence" e função de manter ativo.
-- Rodar uma vez no SQL Editor do Supabase. Não contém segredo nem dado de ninguém.

-- 1. Itens: um por registro, plano, dia etc. (ver docs/servidor.md). Cada linha é de um dono só.
create table public.itens (
  user_id       uuid        not null references auth.users (id) on delete cascade,
  chave         text        not null check (char_length(chave) between 1 and 400),
  valor         jsonb,
  apagado       boolean     not null default false,
  atualizado_ms bigint      not null,
  dispositivo   text        not null check (char_length(dispositivo) between 1 and 100),
  recebido_em   timestamptz not null default clock_timestamp(),
  primary key (user_id, chave),
  check (apagado or valor is not null),
  check (valor is null or pg_column_size(valor) <= 200000)
);

create index itens_recebido_idx on public.itens (user_id, recebido_em);

-- 2. Acesso por linha: cada pessoa só lê o que é dela. Ninguém escreve direto na tabela.
alter table public.itens enable row level security;

create policy "dono le os proprios itens"
  on public.itens for select to authenticated
  using ((select auth.uid()) = user_id);

revoke all on public.itens from anon, authenticated;
grant select on public.itens to authenticated;

-- 3. Envio: único caminho de escrita. O dono vem do login, nunca do que o app manda.
--    Só grava se a versão enviada for mais nova que a guardada (empate: aparelho de nome maior).
create or replace function public.enviar_itens(p_itens jsonb)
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
  if jsonb_typeof(p_itens) is distinct from 'array' or jsonb_array_length(p_itens) > 500 then
    raise exception 'lote invalido' using errcode = '22023';
  end if;

  insert into public.itens as i (user_id, chave, valor, apagado, atualizado_ms, dispositivo, recebido_em)
  select v_user,
         x.chave,
         case when coalesce(x.apagado, false) then null else x.valor end,
         coalesce(x.apagado, false),
         x.atualizado_ms,
         x.dispositivo,
         clock_timestamp()
  from jsonb_to_recordset(p_itens)
       as x (chave text, valor jsonb, apagado boolean, atualizado_ms bigint, dispositivo text)
  on conflict (user_id, chave) do update
    set valor         = excluded.valor,
        apagado       = excluded.apagado,
        atualizado_ms = excluded.atualizado_ms,
        dispositivo   = excluded.dispositivo,
        recebido_em   = clock_timestamp()
    where (i.atualizado_ms, i.dispositivo) < (excluded.atualizado_ms, excluded.dispositivo);

  get diagnostics v_n = row_count;
  return v_n;
end;
$$;

revoke all on function public.enviar_itens(jsonb) from public, anon;
grant execute on function public.enviar_itens(jsonb) to authenticated;

-- 4. Manter ativo: o GitHub chama ping() a cada poucos dias para o projeto grátis não pausar.
create table public.saude (
  id          integer     primary key check (id = 1),
  ultimo_ping timestamptz not null default now()
);
alter table public.saude enable row level security;  -- sem política: ninguém lê nem escreve direto
revoke all on public.saude from anon, authenticated;
insert into public.saude (id) values (1);

create or replace function public.ping()
returns timestamptz
language sql
security definer
set search_path = ''
as $$
  update public.saude set ultimo_ping = now() where id = 1 returning ultimo_ping;
$$;

revoke all on function public.ping() from public;
grant execute on function public.ping() to anon, authenticated;
