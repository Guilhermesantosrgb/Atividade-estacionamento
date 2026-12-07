use db_estacionamento;
delimiter $$

create trigger trg_vaga_historico_precos
after update on tb_vaga
for each row
begin
if old.vl_diurno <> new.vl_diurno then
insert into Historico_Precos(
			id_vaga,
			periodo_alterado,
            preco_antigo,
            preco_novo,
            usuario,
            dt_alteracao)
		values
            (new.id_vaga, 'diurno', old.vl_diurno, new.vl_diurno, user(), now());
    end if;

    if old.vl_pernoite <> new.vl_pernoite then
	insert into Historico_Precos(
				id_vaga,
                periodo_alterado,
                preco_antigo,
                preco_novo,
                usuario,
                dt_alteracao)
        values
            (new.id_vaga, 'pernoite', old.vl_pernoite, new.vl_pernoite, user(), now());
    end if;
end$$

delimiter ;