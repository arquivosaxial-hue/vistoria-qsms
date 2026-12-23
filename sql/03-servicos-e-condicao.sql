-- v1.6.0: item do checklist ligado a um serviço + ajustes de serviços (rodar uma vez)
begin;
alter table public.checklist_itens
  add column if not exists so_servico uuid references public.opcoes(id) on delete set null;

update public.opcoes set nome = 'Assentamento de rede'  where tipo = 'servico' and nome = 'Assentamento de rede (água/esgoto)';
update public.opcoes set nome = 'Movimentação de carga' where tipo = 'servico' and nome = 'Içamento de cargas';

insert into public.opcoes (tipo, nome, ordem) values
  ('servico','Escoramento',2), ('servico','Construção de PV',5), ('servico','Caixa Ralo',6),
  ('servico','Ordem e Arrumação de Canteiro',15)
on conflict (tipo, nome) do nothing;

update public.opcoes o set ordem = v.ordem from (values
  ('Escavação',1),
  ('Escoramento',2),
  ('Repavimentação / asfalto',3),
  ('Assentamento de rede',4),
  ('Construção de PV',5),
  ('Caixa Ralo',6),
  ('Concretagem',7),
  ('Alvenaria',8),
  ('Armação / forma',9),
  ('Instalações elétricas',10),
  ('Demolição',11),
  ('Trabalho em altura',12),
  ('Movimentação de carga',13),
  ('Calçada / meio-fio',14),
  ('Ordem e Arrumação de Canteiro',15)
) v(nome, ordem) where o.tipo = 'servico' and o.nome = v.nome;

update public.checklist_itens set ordem = ordem + 1
 where ordem >= 4 and not exists (select 1 from public.checklist_itens where descricao = 'Uso de cinta adequada para movimentação de carga');
insert into public.checklist_itens (descricao, tipo, ordem) values
  ('Uso de cinta adequada para movimentação de carga', 'Geral', 4)
on conflict (descricao) do nothing;

update public.checklist_itens
   set so_servico = (select id from public.opcoes where tipo = 'servico' and nome = 'Trabalho em altura')
 where descricao = 'Uso de Cinto de Segurança tipo Paraquedista para Trabalho em Altura';
update public.checklist_itens
   set so_servico = (select id from public.opcoes where tipo = 'servico' and nome = 'Movimentação de carga')
 where descricao = 'Uso de cinta adequada para movimentação de carga';
commit;

select 'servico' as lista, ordem, nome, ativo, null as so_com from public.opcoes where tipo = 'servico'
union all
select 'checklist', c.ordem, c.descricao, c.ativo, o.nome from public.checklist_itens c left join public.opcoes o on o.id = c.so_servico
order by 1 desc, 2;
