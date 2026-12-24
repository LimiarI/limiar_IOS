-- Limiar, teste da migração 0004 (itens cifrados). Termina em ROLLBACK. Esperado: cifrados ok.
begin;

insert into auth.users (id, instance_id, aud, role, email) values
  ('00000000-0000-0000-0000-00000000aaa1', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'a@teste.invalid'),
  ('00000000-0000-0000-0000-00000000bbb1', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'b@teste.invalid');

do $$
declare
  n int;
  h_t text; h_p text;
  ida text := repeat('a', 64);
begin
  select texto_hash into h_t from public.termos_vigentes where documento = 'termos';
  select texto_hash into h_p from public.termos_vigentes where documento = 'privacidade';

  -- A: dois itens legíveis, um cifrado, um apagado legível e o cadeado.
  perform set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000aaa1","role":"authenticated"}', true);
  set local role authenticated;
  perform public.registrar_aceite('termos', '0', h_t);
  perform public.registrar_aceite('privacidade', '0', h_p);
  perform public.enviar_itens(('[{"chave":"registro/1","valor":{"t":1},"apagado":false,"atualizado_ms":1,"dispositivo":"A"},'
    || '{"chave":"plano/2","valor":null,"apagado":true,"atualizado_ms":1,"dispositivo":"A"},'
    || '{"chave":"' || ida || '","valor":{"v":1,"n":"x","c":"y"},"apagado":false,"atualizado_ms":1,"dispositivo":"A"},'
    || '{"chave":"cofre","valor":{"v":1,"n":"x","c":"y"},"apagado":false,"atualizado_ms":1,"dispositivo":"A"}]')::jsonb);

  -- B: um item legível.
  perform set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000bbb1","role":"authenticated"}', true);
  perform public.registrar_aceite('termos', '0', h_t);
  perform public.registrar_aceite('privacidade', '0', h_p);
  perform public.enviar_itens('[{"chave":"registro/9","valor":{"t":9},"apagado":false,"atualizado_ms":1,"dispositivo":"B"}]'::jsonb);

  -- A limpa: somem os 2 legíveis, ficam o cifrado e o cadeado; B não é tocado.
  perform set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000aaa1","role":"authenticated"}', true);
  n := public.limpar_itens_legiveis();
  if n <> 2 then raise exception 'limpar apagou % (esperado 2)', n; end if;
  select count(*) into n from public.itens;
  if n <> 2 then raise exception 'A deveria ver 2 itens, viu %', n; end if;

  -- Sem login não chama; anônimo não pode.
  perform set_config('request.jwt.claims', '{}', true);
  begin
    perform public.limpar_itens_legiveis();
    raise exception 'sem login deveria falhar';
  exception when sqlstate '28000' then null;
  end;
  reset role;
  set local role anon;
  begin
    perform public.recomecar_conta();
    raise exception 'anon nao pode chamar';
  exception when insufficient_privilege then null;
  end;
  reset role;

  -- Começar de novo: A fica sem nada; B continua com o dele.
  set local role authenticated;
  perform set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000aaa1","role":"authenticated"}', true);
  n := public.recomecar_conta();
  if n <> 2 then raise exception 'recomecar apagou % (esperado 2)', n; end if;
  select count(*) into n from public.itens;
  if n <> 0 then raise exception 'A deveria ver 0, viu %', n; end if;
  reset role;
  select count(*) into n from public.itens where user_id = '00000000-0000-0000-0000-00000000bbb1';
  if n <> 1 then raise exception 'B deveria manter 1, tem %', n; end if;

  raise notice 'cifrados ok';
end $$;

rollback;
