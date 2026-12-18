-- Limiar, teste do aceite dos termos (migração 0002). Termina em ROLLBACK: não deixa nada no banco.
begin;

insert into auth.users (id, instance_id, aud, role, email) values
  ('00000000-0000-0000-0000-00000000aaa1', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'a@teste.invalid'),
  ('00000000-0000-0000-0000-00000000bbb1', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'b@teste.invalid');

do $$
declare
  n int;
  h_t text; h_p text;
  em1 timestamptz; em2 timestamptz;
begin
  select texto_hash into h_t from public.termos_vigentes where documento = 'termos';
  select texto_hash into h_p from public.termos_vigentes where documento = 'privacidade';

  -- A, sem aceite: não envia itens.
  perform set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000aaa1","role":"authenticated"}', true);
  set local role authenticated;
  if public.aceitou_vigentes() then raise exception 'A ainda nao aceitou'; end if;
  begin
    perform public.enviar_itens('[{"chave":"k","valor":1,"apagado":false,"atualizado_ms":1,"dispositivo":"A"}]'::jsonb);
    raise exception 'envio sem aceite deveria falhar';
  exception when insufficient_privilege then null;
  end;

  -- Versão ou hash errados não valem.
  begin
    perform public.registrar_aceite('termos', '999', h_t);
    raise exception 'versao errada deveria falhar';
  exception when invalid_parameter_value then null;
  end;
  begin
    perform public.registrar_aceite('termos', '0', repeat('0', 64));
    raise exception 'hash errado deveria falhar';
  exception when invalid_parameter_value then null;
  end;

  -- Aceitar só um dos dois ainda não basta; os dois liberam.
  perform public.registrar_aceite('termos', '0', h_t, '1.3.0', 'iOS', 'aparelho-A');
  if public.aceitou_vigentes() then raise exception 'falta a politica de privacidade'; end if;
  em1 := public.registrar_aceite('privacidade', '0', h_p, '1.3.0', 'iOS', 'aparelho-A');
  if not public.aceitou_vigentes() then raise exception 'A aceitou os dois'; end if;

  -- Repetir não duplica e devolve a mesma data.
  em2 := public.registrar_aceite('privacidade', '0', h_p, '1.3.0', 'iOS', 'aparelho-A');
  if em1 <> em2 then raise exception 'a data do aceite nao pode mudar'; end if;
  select count(*) into n from public.aceites;
  if n <> 2 then raise exception 'A deveria ter 2 aceites e tem %', n; end if;

  -- Agora o envio funciona.
  perform public.enviar_itens('[{"chave":"k","valor":1,"apagado":false,"atualizado_ms":1,"dispositivo":"A"}]'::jsonb);

  -- Aceites não se editam nem se apagam pelo app.
  begin
    update public.aceites set versao = '1';
    raise exception 'update nao deveria funcionar';
  exception when insufficient_privilege then null;
  end;
  begin
    delete from public.aceites;
    raise exception 'delete nao deveria funcionar';
  exception when insufficient_privilege then null;
  end;
  begin
    insert into public.aceites (user_id, usuario_ref, documento, versao, texto_hash)
    values ('00000000-0000-0000-0000-00000000aaa1', 'x', 'termos', '7', h_t);
    raise exception 'insert direto nao deveria funcionar';
  exception when insufficient_privilege then null;
  end;
  reset role;

  -- B não vê o aceite de A.
  perform set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000bbb1","role":"authenticated"}', true);
  set local role authenticated;
  select count(*) into n from public.aceites;
  if n <> 0 then raise exception 'B nao pode ver aceites de A (viu %)', n; end if;
  if public.aceitou_vigentes() then raise exception 'B nao aceitou'; end if;
  reset role;

  -- Sem login (anon): não registra, mas lê as versões vigentes.
  set local role anon;
  begin
    perform public.registrar_aceite('termos', '0', h_t);
    raise exception 'anon nao deveria registrar';
  exception when insufficient_privilege then null;
  end;
  select count(*) into n from public.termos_vigentes;
  if n <> 2 then raise exception 'anon deveria ver as 2 versoes vigentes'; end if;
  reset role;

  -- Saiu uma versão nova dos termos: A precisa aceitar de novo.
  update public.termos_vigentes set versao = '1', texto_hash = repeat('a', 64) where documento = 'termos';
  perform set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000aaa1","role":"authenticated"}', true);
  set local role authenticated;
  if public.aceitou_vigentes() then raise exception 'versao nova exige novo aceite'; end if;
  begin
    perform public.enviar_itens('[]'::jsonb);
    raise exception 'envio sem aceite da versao nova deveria falhar';
  exception when insufficient_privilege then null;
  end;
  perform public.registrar_aceite('termos', '1', repeat('a', 64));
  if not public.aceitou_vigentes() then raise exception 'aceitou a versao nova'; end if;
  reset role;

  -- Conta excluída: o aceite fica sem dono identificável, mas continua provável pelo usuario_ref.
  delete from auth.users where id = '00000000-0000-0000-0000-00000000aaa1';
  select count(*) into n from public.aceites where user_id is null and usuario_ref <> '';
  if n <> 3 then raise exception 'os 3 aceites deveriam ficar sem dono (ficaram %)', n; end if;
end $$;

select 'aceites ok' as resultado;

rollback;
