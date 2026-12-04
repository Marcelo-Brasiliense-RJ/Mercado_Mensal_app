-- PASSO 2 de 2 (GRAVA). Estoque pelas fotos de 04/12/2026.
-- Item que ja existe: a quantidade e SUBSTITUIDA (nao soma). Item que nao existe: e criado.
-- Pode rodar 2x sem problema: substitui de novo pelo mesmo valor.
-- NAO zera o que ficou de fora da lista.
do $$
declare h uuid; r record; pid uuid; est numeric; n_sub int := 0; n_novo int := 0;
begin
  select id into h from households where lower(name) like '%brasiliense%' limit 1;
  if h is null then raise exception 'familia Brasiliense nao encontrada'; end if;
  for r in select * from (values
    ('pao de queijo',              1,    'un'),
    ('empanado de frango',         1,    'un'),
    ('morango congelado',          1,    'un'),
    ('file de peito de frango',    1,    'kg'),
    ('kani kama',                  1,    'un'),
    ('ervilha congelada',          1,    'un'),
    ('picole',                     1,    'un'),
    ('ovos',                       5,    'un'),
    ('leite integral',             4,    'un'),
    ('creme de leite',             4,    'un'),
    ('cerveja spaten',             6,    'un'),
    ('cerveja brahma',             1,    'un'),
    ('ketchup',                    2,    'un'),
    ('maionese',                   2,    'un'),
    ('molho rose',                 1,    'un'),
    ('queijo brie',                1,    'un'),
    ('wasabi',                     1,    'un'),
    ('azeitona',                   1,    'un'),
    ('vinho cabernet sauvignon',   1,    'un'),
    ('biscoito maizena',           1,    'un'),
    ('abacate',                    1,    'un'),
    ('alface',                     1,    'un'),
    ('pimentao',                   1,    'un'),
    ('cebola',                     0.6,  'kg'),
    ('molho de tomate',            4,    'un'),
    ('passata de tomate',          2,    'un'),
    ('oleo de soja',               5,    'un'),
    ('vinagre de arroz',           2,    'un'),
    ('suco concentrado de guarana',1,    'un'),
    ('cha de camomila',            1,    'un'),
    ('farofa',                     1,    'un'),
    ('mel',                        2,    'un'),
    ('pessego em calda',           1,    'un'),
    ('leite condensado',           2,    'un'),
    ('milho verde',                1,    'un'),
    ('extrato de tomate',          3,    'un'),
    ('tomate pelado',              1,    'un'),
    ('sardinha',                   3,    'un'),
    ('mistura para bolo',          3,    'un'),
    ('farinha panko',              1,    'un'),
    ('macarrao conchiglie',        1,    'un'),
    ('macarrao espaguete',         1,    'un'),
    ('achocolatado',               1,    'un'),
    ('batata palha',               1,    'un'),
    ('milho de pipoca',            1,    'un'),
    ('pipoca de micro-ondas',      1,    'un'),
    ('fermento biologico',         1,    'un'),
    ('sazon',                      1,    'un'),
    ('caldo de galinha',           1,    'un'),
    ('cookie',                     2,    'un'),
    ('biscoito wafer',             4,    'un'),
    ('salgadinho skiny',           2,    'un'),
    ('torrada',                    1,    'un'),
    ('saco de lixo',               3,    'un'),
    ('pao de forma',               1,    'un'),
    ('pao de hamburguer',          1,    'un'),
    ('bisnaguinho',                2,    'un'),
    ('tempero',                    3,    'un'),
    ('petisco gato',               1,    'un'),
    ('racao gato',                 1,    'un')
  ) v(nome, qtd, unidade) loop
    select p.id, p.current_stock into pid, est from products p
     where p.household_id = h and translate(lower(trim(p.name)),'áàâãäéèêëíìîïóòôõöúùûüç','aaaaaeeeeiiiiooooouuuuc') = r.nome limit 1;
    if pid is null then
      insert into products (household_id, name, unit, current_stock, last_inventory_at)
        values (h, r.nome, r.unidade, r.qtd, now()) returning id into pid;
      perform mercado_log_event(h, pid, r.nome, 'estoque_ajustado', 0, r.qtd, r.qtd, 'web', '{"fonte":"fotos 04/12"}');
      n_novo := n_novo + 1;
    else
      update products set current_stock = r.qtd, last_inventory_at = now(), updated_at = now() where id = pid;
      perform mercado_log_event(h, pid, r.nome, 'estoque_ajustado', est, r.qtd, r.qtd, 'web', '{"fonte":"fotos 04/12"}');
      n_sub := n_sub + 1;
    end if;
  end loop;
  raise notice 'pronto: % substituidos, % novos', n_sub, n_novo;
end $$;
