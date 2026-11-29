-- dados de demonstracao: 14 dias de fornadas, vendas e reservas retiradas
-- SO PARA TESTE LOCAL. Nao rode no banco da loja: o script se recusa se ja houver fornadas.
-- Rode depois do schema.sql, no SQL Editor do Supabase.

do $$
declare
  v_dia   date;
  v_hora  time;
  v_ini   timestamptz;
  v_forn  bigint;
  v_feitos int;
  v_balcao int;
  v_sobra  int := 0;
  v_qtd    int;
  v_t      timestamptz;
  v_n      int := 0;
  i        int;
begin
  if exists (select 1 from fornada) then
    raise exception 'O banco já tem fornadas. Este script é só para um banco novo de teste.';
  end if;
  perform setseed(0.42);

  for v_dia in select generate_series(current_date - 14, current_date - 1, interval '1 day')::date loop
    foreach v_hora in array array['06:30', '11:00', '16:30']::time[] loop
      v_ini := (v_dia + v_hora) at time zone 'America/Sao_Paulo';
      v_feitos := case v_hora when '06:30' then 60 when '11:00' then 30 else 50 end
                  + (random() * 10)::int
                  + case when extract(isodow from v_dia) in (6, 7) then 15 else 0 end;

      -- a 1a fornada do dia descarta a sobra da noite; as outras somam a sobra ao balcao
      insert into fornada (produto_id, quantidade, sobra, descarte, criada_em)
      values (1, v_feitos,
              case when v_hora = '06:30' then 0 else v_sobra end,
              case when v_hora = '06:30' then v_sobra else 0 end, v_ini)
      returning id into v_forn;
      v_balcao := v_feitos + case when v_hora = '06:30' then 0 else v_sobra end;

      -- 1 a 2 reservas retiradas por fornada
      for i in 1 .. 1 + (random())::int loop
        v_qtd := 2 + (random() * 6)::int;
        v_n := v_n + 1;
        insert into reserva (codigo, produto_id, fornada_id, nome, contato, quantidade, status, criada_em, atualizada_em)
        values ('DM-' || lpad(v_n::text, 4, '0'), 1, v_forn, 'Cliente teste ' || v_n, 'teste' || v_n || '@exemplo.com',
                v_qtd, 'retirada', v_ini - interval '20 minutes', v_ini + (random() * 40 || ' minutes')::interval);
        v_balcao := v_balcao - v_qtd;
      end loop;

      -- vendas no balcao nas horas seguintes, mais no inicio (pico)
      v_t := v_ini + interval '5 minutes';
      while v_balcao > 3 and v_t < v_ini + interval '4 hours' loop
        v_qtd := least(v_balcao - 2, 1 + (random() * 8)::int);
        insert into venda (fornada_id, quantidade, criada_em) values (v_forn, v_qtd, v_t);
        v_balcao := v_balcao - v_qtd;
        v_t := v_t + ((4 + random() * (extract(epoch from v_t - v_ini) / 60 / 4)) || ' minutes')::interval;
      end loop;
      v_sobra := greatest(v_balcao, 0);
    end loop;
  end loop;

  update produto set situacao = 'acabou', disponivel_desde = null, avisado_em = null, atualizado_em = now() where id = 1;
  raise notice 'Pronto: % fornadas, % vendas, % reservas retiradas.',
    (select count(*) from fornada), (select count(*) from venda), (select count(*) from reserva);
end $$;
