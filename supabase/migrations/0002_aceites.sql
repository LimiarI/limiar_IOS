-- Limiar, migração 0002: aceite dos Termos de Uso e da Política de Privacidade.
-- Rodar uma vez no SQL Editor do Supabase, depois da 0001. Não contém segredo nem dado de ninguém.
--
-- Ideia: cada aceite é um registro que só cresce (nunca se edita nem se apaga pelo app), com a data do
-- SERVIDOR, a versão e o código (hash) do texto exato que a pessoa viu. Sem o aceite da versão vigente,
-- o servidor não recebe os dados da pessoa.

-- 1. Versões vigentes. Informação pública (o app precisa saber qual versão exibir).
create table public.termos_vigentes (
  documento     text        primary key check (documento in ('termos', 'privacidade')),
  versao        text        not null check (char_length(versao) between 1 and 20),
  texto_hash    text        not null check (texto_hash ~ '^[0-9a-f]{64}$'),
  vigente_desde timestamptz not null default now()
);
alter table public.termos_vigentes enable row level security;
create policy "todos leem as versoes vigentes"
  on public.termos_vigentes for select to anon, authenticated using (true);
revoke all on public.termos_vigentes from anon, authenticated;
grant select on public.termos_vigentes to anon, authenticated;

-- Rascunho: troca na onda de documentação, quando os textos reais existirem (versão 1 e hash do texto final).
insert into public.termos_vigentes (documento, versao, texto_hash) values
  ('termos',      '0', encode(sha256('rascunho-termos-0'::bytea), 'hex')),
  ('privacidade', '0', encode(sha256('rascunho-privacidade-0'::bytea), 'hex'));

-- 2. Aceites: só crescem. user_id fica nulo se a conta for excluída; usuario_ref (hash do id) permite
--    ao titular provar o próprio aceite depois, sem identificá-lo no banco. Prazo de guarda: decidir com advogado.
create table public.aceites (
  id          bigint      generated always as identity primary key,
  user_id     uuid        references auth.users (id) on delete set null,
  usuario_ref text        not null,
  documento   text        not null check (documento in ('termos', 'privacidade')),
  versao      text        not null,
  texto_hash  text        not null check (texto_hash ~ '^[0-9a-f]{64}$'),
  aceito_em   timestamptz not null default now(),
  app_versao  text,
  plataforma  text,
  dispositivo text,
  ip          text,
  user_agent  text
);
create unique index aceites_unico on public.aceites (user_id, documento, versao);

alter table public.aceites enable row level security;
create policy "dono le os proprios aceites"
  on public.aceites for select to authenticated
  using ((select auth.uid()) = user_id);
revoke all on public.aceites from anon, authenticated;
grant select on public.aceites to authenticated;

-- 3. Registrar: só aceita a versão e o hash que estão vigentes. Data, IP e navegador vêm do servidor.
create or replace function public.registrar_aceite(
  p_documento   text,
  p_versao      text,
  p_texto_hash  text,
  p_app_versao  text default null,
  p_plataforma  text default null,
  p_dispositivo text default null
)
returns timestamptz
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user uuid := auth.uid();
  v_cab  json;
  v_ip   text;
  v_ua   text;
  v_em   timestamptz;
begin
  if v_user is null then
    raise exception 'sem login' using errcode = '28000';
  end if;
  if not exists (
    select 1 from public.termos_vigentes t
    where t.documento = p_documento and t.versao = p_versao and t.texto_hash = p_texto_hash
  ) then
    raise exception 'versao nao vigente' using errcode = '22023';
  end if;

  begin
    v_cab := nullif(current_setting('request.headers', true), '')::json;
    v_ip  := nullif(btrim(split_part(coalesce(v_cab ->> 'x-forwarded-for', ''), ',', 1)), '');
    v_ua  := left(v_cab ->> 'user-agent', 300);
  exception when others then
    v_ip := null; v_ua := null;
  end;

  insert into public.aceites (user_id, usuario_ref, documento, versao, texto_hash,
                              app_versao, plataforma, dispositivo, ip, user_agent)
  values (v_user, encode(sha256(v_user::text::bytea), 'hex'), p_documento, p_versao, p_texto_hash,
          left(p_app_versao, 20), left(p_plataforma, 20), left(p_dispositivo, 100), v_ip, v_ua)
  on conflict (user_id, documento, versao) do nothing;

  select a.aceito_em into v_em from public.aceites a
   where a.user_id = v_user and a.documento = p_documento and a.versao = p_versao;
  return v_em;
end;
$$;
revoke all on function public.registrar_aceite(text, text, text, text, text, text) from public, anon;
grant execute on function public.registrar_aceite(text, text, text, text, text, text) to authenticated;

-- 4. A pessoa aceitou todas as versões vigentes?
create or replace function public.aceitou_vigentes()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select auth.uid() is not null
     and not exists (
       select 1 from public.termos_vigentes t
       where not exists (
         select 1 from public.aceites a
         where a.user_id = auth.uid() and a.documento = t.documento
           and a.versao = t.versao and a.texto_hash = t.texto_hash));
$$;
revoke all on function public.aceitou_vigentes() from public, anon;
grant execute on function public.aceitou_vigentes() to authenticated;

-- 5. Envio de itens passa a exigir o aceite vigente (mesma função da 0001, com a verificação no início).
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
  if not public.aceitou_vigentes() then
    raise exception 'aceite pendente' using errcode = '42501';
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
