use db_estacionamento;

select * from tb_mensalidade order by id_mensalidade;
select * from tb_uso_avulso;

select * from vw_vagas_disponiveis;

call sp_vagas_disponiveis(
date_add(curdate(), interval 5 day),
date_add(curdate(), interval 9 day)
);

call sp_proxima_vaga_avulso();

call sp_finalizar_uso_avulso(3, true);
select * from tb_uso_avulso where id_uso_avulso = 3;
call sp_finalizar_uso_avulso(3, true);
select * from tb_uso_avulso where id_uso_avulso = 3;

select * from vw_total_recebido;
select * from vw_total_a_receber;

call sp_total_financeiro(month(curdate()), year(curdate()));

call sp_total_financeiro(
month(date_sub(curdate(), interval 1 month)),
year(date_sub(curdate(), interval 1 month))
);

call sp_gerar_inadimplentes();
call sp_gerar_inadimplentes();

call sp_arquivar_contratos_finalizados();
select * from contratos_finalizados;
select * from tb_contrato;

update tb_vaga set vl_diurno = 35.00 where id_vaga = 1;
select * from Historico_Precos;

update tb_vaga set vl_diurno = 38.00 where id_vaga = 1;
update tb_vaga set vl_diurno = 40.00, vl_pernoite = 27.00 where id_vaga = 2;
select * from Historico_Precos;

update tb_vaga set vl_diurno = 35.00 where id_vaga = 1;
update tb_vaga set vl_diurno = 35.00, vl_pernoite = 25.00 where id_vaga = 2;
select * from Historico_Precos;