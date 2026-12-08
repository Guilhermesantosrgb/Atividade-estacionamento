use db_estacionamento;
delimiter $$

create procedure sp_vagas_disponiveis(
in p_dt_inicio date,
in p_dt_fim date)
begin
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
join tb_contrato c
on c.id_contrato = vc.id_contrato
where vc.id_vaga = v.id_vaga
and vc.periodo = p.periodo
and c.status_contrato = 'ativo'
and c.dt_inicio <= p_dt_fim
and c.dt_fim >= p_dt_inicio)
and not exists(
select 1
from tb_uso_avulso u
where u.id_vaga = v.id_vaga
and u.periodo = p.periodo
and u.dt_saida is null)
order by v.nr_vaga, p.periodo;
end$$

delimiter ;


delimiter $$
create procedure sp_proxima_vaga_avulso()
begin
declare v_periodo varchar(10);

if time(now()) between '08:00:00' and '17:59:59' then
set v_periodo = 'diurno';
else
set v_periodo = 'pernoite';
end if;

select
	v.id_vaga,
	v.nr_vaga,
	v_periodo as periodo,
	case when v_periodo = 'diurno' then v.vl_diurno else v.vl_pernoite end as vl_vaga
    from tb_vaga v
where not exists(
select 1
from tb_contrato_vaga vc
join tb_contrato c
on c.id_contrato = vc.id_contrato
where vc.id_vaga = v.id_vaga
and vc.periodo = v_periodo
and c.status_contrato = 'ativo'
and curdate() between c.dt_inicio and c.dt_fim)
    and not exists (
select 1
from tb_uso_avulso u
where u.id_vaga = v.id_vaga
and u.dt_saida is null)
order by v.nr_vaga
limit 1;
end$$

delimiter ;



delimiter $$
create procedure sp_total_financeiro(
in p_mes int,
in p_ano int)
begin
declare v_recebido_contratos decimal(10,2) default 0;
declare v_recebido_avulso decimal(10,2) default 0;
declare v_a_receber decimal(10,2) default 0;

select coalesce(sum(vl_parcela), 0) into v_recebido_contratos
from tb_mensalidade
where dt_pagamento is not null
and month(dt_pagamento) = p_mes
and year(dt_pagamento) = p_ano;

select coalesce(sum(vl_cobrado), 0) into v_recebido_avulso
from tb_uso_avulso
where dt_saida is not null
and month(dt_saida) = p_mes
and year(dt_saida) = p_ano;

select coalesce(sum(vl_parcela), 0) into v_a_receber
from tb_mensalidade
where dt_pagamento is null
and month(dt_vencimento) = p_mes
and year(dt_vencimento) = p_ano;

select
p_mes as mes,
p_ano as ano,
v_recebido_contratos + v_recebido_avulso as total_recebido,
v_a_receber as total_a_receber;
end$$

delimiter ;




delimiter $$
create procedure sp_gerar_inadimplentes()
begin
declare v_inicio_mes_atual date;
declare v_inicio_mes_anterior date;

set v_inicio_mes_atual = date_format(curdate(), '%Y-%m-01');
set v_inicio_mes_anterior = date_sub(v_inicio_mes_atual, interval 1 month);

drop temporary table if exists Inadimplentes;

create temporary table Inadimplentes as
select
	cl.id_cliente,
	cl.nm_cliente,
	cl.cpf_cnpj,
	cl.nm_endereco,
	cl.nr_endereco,
	cl.nm_cidade,
	cl.nr_cep,
	ct.id_contrato,
	m.nr_parcela,
	m.dt_vencimento,
	m.vl_parcela as vl_em_atraso
from tb_mensalidade m
join tb_contrato ct 
on ct.id_contrato = m.id_contrato
join tb_cliente cl 
on cl.id_cliente = ct.id_cliente
where m.dt_pagamento is null
and m.dt_vencimento >= v_inicio_mes_anterior
and m.dt_vencimento < v_inicio_mes_atual;

select * from Inadimplentes;
end$$

delimiter ;



delimiter $$

create procedure sp_arquivar_contratos_finalizados()
begin
start transaction;

insert into contratos_finalizados
		(id_contrato_original,
        id_cliente,
        tipo_contrato,
        nr_vagas,
        dt_inicio,
        dt_fim,
		forma_pagamento,
		nr_parcelas,
		vl_total,
		dt_arquivamento)
select
	c.id_contrato, c.id_cliente, c.tipo_contrato, c.nr_vagas, c.dt_inicio, c.dt_fim,
	c.forma_pagamento, c.nr_parcelas, c.vl_total, now()
from tb_contrato c
where c.dt_fim < curdate()
and not exists (
	select 1
	from tb_mensalidade m
	where m.id_contrato = c.id_contrato
	and m.dt_pagamento is null);

delete from tb_contrato_vaga
where id_contrato in (select id_contrato_original from contratos_finalizados);

delete from tb_mensalidade
where id_contrato in (select id_contrato_original from contratos_finalizados);

delete from tb_contrato
where id_contrato in (select id_contrato_original from contratos_finalizados);

commit;
end$$

delimiter ;




delimiter $$

create procedure sp_finalizar_uso_avulso(
in p_id_uso_avulso int,
in p_comprovante boolean
)
begin
declare v_valor decimal(10,2);
declare v_desconto decimal(5,2) default 0;

select
	case u.periodo when 'diurno' then v.vl_diurno else v.vl_pernoite end,
	case when p_comprovante = true and u.id_convenio is not null
			then coalesce(cvn.pc_desconto, 0) else 0 end
into v_valor, v_desconto
from tb_uso_avulso u
join tb_vaga v
on v.id_vaga = u.id_vaga
left join tb_convenio cvn
on cvn.id_convenio = u.id_convenio
where u.id_uso_avulso = p_id_uso_avulso
and u.dt_saida is null;

if v_valor is not null then
	update tb_uso_avulso
	set dt_saida = now(),
		comprovante_convenio = p_comprovante,
		vl_cobrado = v_valor - (v_valor * v_desconto / 100)
	where id_uso_avulso = p_id_uso_avulso;
    end if;
end$$

delimiter ;