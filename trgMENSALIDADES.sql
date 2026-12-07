use db_estacionamento;
delimiter $$

create trigger trg_contrato_gerar_mensalidades
after insert on tb_contrato
for each row
begin
    declare v_indice int default 1;
    declare v_valor_parcela decimal(10,2);

    if new.forma_pagamento = 'a_vista' then
	insert into tb_mensalidade
		(id_contrato, 
        nr_parcela,
        dt_vencimento,
        dt_pagamento,
        vl_parcela,
        status_pagamento)
        values
		(new.id_contrato, 1, new.dt_inicio, new.dt_inicio, new.vl_total, 'pago');
    
	else
	set v_valor_parcela = new.vl_total / new.nr_parcelas;
	while v_indice <= new.nr_parcelas do
	insert into tb_mensalidade
		(id_contrato,
		nr_parcela,
		dt_vencimento,
		dt_pagamento,
		vl_parcela,
		status_pagamento)
	values
		(new.id_contrato,
		v_indice,
		date_add(new.dt_inicio, interval (v_indice - 1) month), null,
		v_valor_parcela, 'nao_pago');

	set v_indice = v_indice + 1;
	end while;
    end if;
end$$

delimiter ;