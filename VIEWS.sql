use db_estacionamento;
create view vw_vagas_disponiveis as
select
    v.id_vaga,
    v.nr_vaga,
    p.periodo as periodo_disponivel,
    case p.periodo when 'diurno' then v.vl_diurno else v.vl_pernoite end as vl_vaga
from tb_vaga v
cross join (select 'diurno' as periodo union select 'pernoite') p
where not exists(
select 1
from tb_contrato_vaga vc
join tb_contrato c on c.id_contrato = vc.id_contrato
where vc.id_vaga = v.id_vaga
and vc.periodo = p.periodo
and c.status_contrato = 'ativo'
and curdate() between c.dt_inicio and c.dt_fim)
and not exists(
select 1
from tb_uso_avulso u
where u.id_vaga = v.id_vaga
and u.periodo = p.periodo
and u.dt_saida is null);


create view vw_total_recebido as
select ano, mes, sum(valor) as total_recebido
from (
select year(dt_pagamento) as ano, month(dt_pagamento) as mes, vl_parcela as valor
from tb_mensalidade
where dt_pagamento is not null
union all
select year(dt_saida), month(dt_saida), vl_cobrado
from tb_uso_avulso
where dt_saida is not null
) t
group by ano, mes;

create view vw_total_a_receber as
select
year(dt_vencimento) as ano,
month(dt_vencimento) as mes,
sum(vl_parcela) as total_a_receber
from tb_mensalidade
where dt_pagamento is null
group by year(dt_vencimento), month(dt_vencimento);