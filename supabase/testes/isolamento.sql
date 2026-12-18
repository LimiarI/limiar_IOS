-- Limiar, teste de isolamento: uma conta não vê nem altera o que é de outra.
-- Rodar no SQL Editor depois das migrações 0001 e 0002. Tudo acontece numa transação que termina em ROLLBACK:
-- não deixa nada no banco. Se algo falhar, aparece o erro dizendo o que quebrou.
begin;

insert into auth.users (id, instance_id, aud, role, email) values
  ('00000000-0000-0000-0000-00000000aaa1', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'a@teste.invalid'),
  ('00000000-0000-0000-0000-00000000bbb1', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'b@teste.invalid');

-- Migração 0002: o envio exige aceite. Aqui os dois já aceitaram (o teste de aceite está em aceites.sql).
insert into public.aceites (user_id, usuario_ref, documento, versao, texto_hash)
select u.id, 'teste', t.documento, t.versao, t.texto_hash
from auth.users u cross join public.termos_vigentes t
where u.email like '%@teste.invalid';

do $$
declare
  n int;
  v jsonb;
begin
  -- A envia um item e o vê.
  perform set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000aaa1","role":"authenticated"}', true);
  set local role authenticated;
  perform public.enviar_itens('[{"chave":"humor:2026-12-18","valor":3,"apagado":false,"atualizado_ms":1000,"dispositivo":"A"}]'::jsonb);
  select count(*) into n from public.itens;
  if n <> 1 then raise exception 'A deveria ver 1 item e viu %', n; end if;

  -- Versão mais antiga não sobrescreve; mais nova sobrescreve.
  perform public.enviar_itens('[{"chave":"humor:2026-12-18","valor":1,"apagado":false,"atualizado_ms":500,"dispositivo":"A"}]'::jsonb);
  select valor into v from public.itens where chave = 'humor:2026-12-18';
  if v <> '3'::jsonb then raise exception 'versao antiga nao pode vencer (valor %)', v; end if;
  perform public.enviar_itens('[{"chave":"humor:2026-12-18","valor":4,"apagado":false,"atualizado_ms":2000,"dispositivo":"A"}]'::jsonb);
  select valor into v from public.itens where chave = 'humor:2026-12-18';
  if v <> '4'::jsonb then raise exception 'versao nova deveria vencer (valor %)', v; end if;

  -- Apagar vira marca de apagado (continua na tabela, sem valor).
  perform public.enviar_itens('[{"chave":"humor:2026-12-18","apagado":true,"atualizado_ms":3000,"dispositivo":"A"}]'::jsonb);
  select count(*) into n from public.itens where apagado and valor is null;
  if n <> 1 then raise exception 'a marca de apagado nao foi gravada'; end if;

  -- A nao escreve direto na tabela.
  begin
    insert into public.itens (user_id, chave, valor, apagado, atualizado_ms, dispositivo)
    values ('00000000-0000-0000-0000-00000000aaa1', 'x', '1', false, 1, 'A');
    raise exception 'escrita direta nao deveria funcionar';
  exception when insufficient_privilege then null;
  end;
  reset role;

  -- B não vê nada de A e não consegue escrever como A.
  perform set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000bbb1","role":"authenticated"}', true);
  set local role authenticated;
  select count(*) into n from public.itens;
  if n <> 0 then raise exception 'B nao pode ver itens de A (viu %)', n; end if;
  perform public.enviar_itens('[{"chave":"humor:2026-12-18","valor":9,"apagado":false,"atualizado_ms":9000,"dispositivo":"B"}]'::jsonb);
  select count(*) into n from public.itens;
  if n <> 1 then raise exception 'B deveria ver so o proprio item (viu %)', n; end if;
  reset role;

  -- O item de A continua intacto (marca de apagado).
  select count(*) into n from public.itens
   where user_id = '00000000-0000-0000-0000-00000000aaa1' and apagado and atualizado_ms = 3000;
  if n <> 1 then raise exception 'o item de A foi alterado por B'; end if;

  -- Sem login (anon) nao envia nem le; ping funciona.
  set local role anon;
  begin
    perform public.enviar_itens('[]'::jsonb);
    raise exception 'anon nao deveria enviar';
  exception when insufficient_privilege then null;
  end;
  begin
    perform count(*) from public.itens;
    raise exception 'anon nao deveria ler a tabela';
  exception when insufficient_privilege then null;
  end;
  perform public.ping();
  reset role;
end $$;

select 'isolamento ok' as resultado;

rollback;
