-- Limiar, teste da exclusão de conta (migração 0003). Termina em ROLLBACK.
begin;

insert into auth.users (id, instance_id, aud, role, email) values
  ('00000000-0000-0000-0000-00000000aaa1', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'a@teste.invalid'),
  ('00000000-0000-0000-0000-00000000bbb1', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'b@teste.invalid');

do $$
declare
  n int;
  h_t text; h_p text;
begin
  select texto_hash into h_t from public.termos_vigentes where documento = 'termos';
  select texto_hash into h_p from public.termos_vigentes where documento = 'privacidade';

  -- A e B aceitam e enviam um item cada.
  perform set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000aaa1","role":"authenticated"}', true);
  set local role authenticated;
  perform public.registrar_aceite('termos', '0', h_t);
  perform public.registrar_aceite('privacidade', '0', h_p);
  perform public.enviar_itens('[{"chave":"k","valor":1,"apagado":false,"atualizado_ms":1,"dispositivo":"A"}]'::jsonb);

  perform set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000bbb1","role":"authenticated"}', true);
  perform public.registrar_aceite('termos', '0', h_t);
  perform public.registrar_aceite('privacidade', '0', h_p);
  perform public.enviar_itens('[{"chave":"k","valor":2,"apagado":false,"atualizado_ms":1,"dispositivo":"B"}]'::jsonb);

  -- Sem login não exclui; anônimo não pode nem chamar.
  perform set_config('request.jwt.claims', '{}', true);
  begin
    perform public.excluir_minha_conta();
    raise exception 'sem login deveria falhar';
  exception when sqlstate '28000' then null;
  end;
  reset role;
  set local role anon;
  begin
    perform public.excluir_minha_conta();
    raise exception 'anon nao pode chamar';
  exception when insufficient_privilege then null;
  end;
  reset role;

  -- A exclui a própria conta.
  set local role authenticated;
  perform set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000aaa1","role":"authenticated"}', true);
  perform public.excluir_minha_conta();
  reset role;

  -- Conta e itens de A sumiram; os de B ficam; a prova de aceite de A fica sem dono.
  select count(*) into n from auth.users where id = '00000000-0000-0000-0000-00000000aaa1';
  if n <> 0 then raise exception 'conta de A deveria ter sumido'; end if;
  select count(*) into n from public.itens where user_id = '00000000-0000-0000-0000-00000000aaa1';
  if n <> 0 then raise exception 'itens de A deveriam ter sumido'; end if;
  select count(*) into n from public.itens where user_id = '00000000-0000-0000-0000-00000000bbb1';
  if n <> 1 then raise exception 'item de B deveria continuar'; end if;
  select count(*) into n from public.aceites where user_id is null;
  if n <> 2 then raise exception 'prova de aceite de A deveria ficar sem dono (tem %)', n; end if;
  select count(*) into n from public.aceites where user_id = '00000000-0000-0000-0000-00000000bbb1';
  if n <> 2 then raise exception 'aceites de B deveriam ficar'; end if;
end $$;

select 'exclusao ok' as resultado;
rollback;
