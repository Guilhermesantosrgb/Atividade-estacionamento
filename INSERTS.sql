use db_estacionamento;

insert into tb_cliente
(cpf_cnpj, nm_cliente, nr_telefone, nm_endereco, nr_endereco, nm_cidade, nr_cep, tipo_cliente) values
('31245678901', 'Bruno Henrique Tavares', '11991234567', 'Rua dos Pinheiros', 320, 'Sao Paulo', '05422000', 'regular'),
('42356789012', 'Juliana Martins Cardoso', '11982345678', 'Avenida Brigadeiro Luis Antonio', 2150, 'Sao Paulo', '01402000', 'regular'),
('53467890123', 'Thiago Nascimento Rocha', '11973456789', 'Rua Oscar Freire', 745, 'Sao Paulo', '01426001', 'regular'),
('64578901234', 'Camila Ferreira Duarte', '11964567890', 'Rua Domingos de Morais', 1890, 'Sao Paulo', '04010100', 'regular'),
('12345678000190', 'Nexus Tecnologia Ltda', '1132567800', 'Avenida Berrini', 1200, 'Sao Paulo', '04571000', 'juridico'),
('23456789000101', 'Arena Shows e Eventos SA', '1133678900', 'Avenida Marques de Sao Vicente', 1767, 'Sao Paulo', '01139001', 'juridico'),
('34567890000112', 'Clinica Saude Total Ltda', '1134789000', 'Rua Pamplona', 818, 'Sao Paulo', '01405001', 'juridico'),
('45678901000123', 'Delta Logistica Ltda', '1135890100', 'Avenida Ipiranga', 344, 'Sao Paulo', '01046010', 'juridico'),
('75689012345', 'Diego Alves Pereira', '11955678901', 'Rua Teodoro Sampaio', 1020, 'Sao Paulo', '05406050', 'avulso'),
('86790123456', 'Larissa Gomes Batista', '11946789012', 'Rua Haddock Lobo', 595, 'Sao Paulo', '01414001', 'avulso'),
('97801234567', 'Marcelo Souza Lima', '11937890123', 'Avenida Reboucas', 3970, 'Sao Paulo', '05402600', 'avulso'),
('08912345678', 'Aline Costa Ramos', '11928901234', 'Rua da Consolacao', 2300, 'Sao Paulo', '01302001', 'avulso');

insert into tb_veiculo (id_cliente, nr_placa, nm_modelo, nm_cor) values
(1, 'ABC1D23', 'Corolla', 'Prata'),
(2, 'DEF4G56', 'HR-V', 'Branco'),
(3, 'GHI7J89', 'Compass', 'Preto'),
(4, 'JKL0M12', 'Onix', 'Cinza'),
(5, 'MNO3P45', 'Nivus', 'Azul'),
(5, 'PQR6S78', 'Virtus', 'Cinza'),
(6, 'STU9V01', 'Hilux', 'Branco'),
(7, 'VWX2Y34', 'Tracker', 'Vermelho'),
(8, 'YZA5B67', 'Strada', 'Branco'),
(9, 'BCD8E90', 'HB20', 'Vermelho'),
(10, 'EFG1H23', 'Pulse', 'Cinza'),
(11, 'HIJ4K56', 'Kicks', 'Preto'),
(12, 'KLM7N89', 'Argo', 'Azul');

insert into tb_vaga (nr_vaga, vl_diurno, vl_pernoite) values
('A01', 35.00, 25.00),
('A02', 35.00, 25.00),
('A03', 35.00, 25.00),
('A04', 35.00, 25.00),
('A05', 35.00, 25.00),
('B01', 28.00, 18.00),
('B02', 28.00, 18.00),
('B03', 28.00, 18.00),
('B04', 28.00, 18.00),
('B05', 28.00, 18.00);

insert into tb_convenio (nm_empresa, pc_desconto) values
('Academia Forma Fisica', 30.00),
('Mercado Central Plus', 40.00),
('Restaurante Casa Verde', 20.00),
('Livraria Pagina Viva', 15.00);

insert into tb_contrato
(id_cliente, tipo_contrato, nr_vagas, dt_inicio, dt_fim, forma_pagamento, nr_parcelas, vl_total) values
(1, 'regular', 1, curdate(), date_add(curdate(), interval 3 month), 'a_vista', 1, 1050.00),
(2, 'regular', 1, date_sub(curdate(), interval 2 month), date_add(curdate(), interval 1 month), 'parcelado', 3, 600.00),
(5, 'juridico', 2, date_sub(curdate(), interval 1 month), date_add(curdate(), interval 3 month), 'parcelado', 4, 2800.00),
(7, 'juridico', 1, date_sub(curdate(), interval 1 month), date_add(curdate(), interval 2 month), 'parcelado', 3, 1350.00),
(6, 'evento', 2, date_add(curdate(), interval 5 day), date_add(curdate(), interval 9 day), 'a_vista', 1, 400.00),
(6, 'evento', 2, date_sub(curdate(), interval 20 day), date_sub(curdate(), interval 17 day), 'a_vista', 1, 360.00),
(3, 'regular', 1, date_sub(curdate(), interval 4 month), date_sub(curdate(), interval 2 month), 'parcelado', 2, 700.00),
(4, 'regular', 1, date_sub(curdate(), interval 3 month), date_sub(curdate(), interval 10 day), 'parcelado', 3, 540.00);

insert into tb_contrato_vaga (id_contrato, id_vaga, periodo) values
(1, 1, 'diurno'),
(2, 1, 'pernoite'),
(3, 2, 'diurno'),
(3, 3, 'diurno'),
(4, 4, 'diurno'),
(4, 4, 'pernoite'),
(5, 6, 'pernoite'),
(5, 7, 'pernoite'),
(6, 8, 'diurno'),
(6, 9, 'diurno'),
(7, 5, 'diurno'),
(8, 10, 'pernoite');

update tb_mensalidade
set dt_pagamento = dt_vencimento, status_pagamento = 'pago'
where id_contrato = 2 and nr_parcela in (1, 2);

update tb_mensalidade
set dt_pagamento = dt_vencimento, status_pagamento = 'pago'
where id_contrato = 4 and nr_parcela = 1;

update tb_mensalidade
set dt_pagamento = dt_vencimento, status_pagamento = 'pago'
where id_contrato = 7;

update tb_mensalidade
set dt_pagamento = dt_vencimento, status_pagamento = 'pago'
where id_contrato = 8 and nr_parcela in (1, 2);

insert into tb_uso_avulso
(id_veiculo, id_vaga, id_convenio, periodo, dt_entrada, dt_saida, comprovante_convenio, vl_cobrado) values
(10, 5, 2, 'diurno', date_sub(now(), interval 4 hour), date_sub(now(), interval 1 hour), true, 21.00),
(11, 9, 1, 'diurno', date_sub(now(), interval 5 hour), date_sub(now(), interval 2 hour), false, 28.00),
(12, 6, 3, 'diurno', date_sub(now(), interval 35 minute), null, false, 0.00),
(13, 10, null, 'pernoite', date_sub(now(), interval 20 hour), date_sub(now(), interval 8 hour), false, 18.00);