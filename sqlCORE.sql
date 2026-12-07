Create database db_estacionamento;
use db_estacionamento;

Create table tb_cliente(
id_cliente int auto_increment primary key,
cpf_cnpj varchar(14) not null unique,
nm_cliente varchar(100) not null,
nr_telefone varchar(15) not null,
nm_endereco varchar(100) not null,
nr_endereco int not null,
nm_cidade varchar(60) not null,
nr_cep char(8) not null,
tipo_cliente varchar(15) not null
check(tipo_cliente in ('regular', 'juridico', 'avulso'))
);

Create table tb_veiculo(
id_veiculo int auto_increment primary key,
id_cliente int not null,
nr_placa char(7) not null unique,
nm_modelo varchar(50) not null,
nm_cor varchar(30) not null,
foreign key (id_cliente) references tb_cliente(id_cliente)
);

Create table tb_vaga(
id_vaga int auto_increment primary key,
nr_vaga varchar(15) not null unique,
vl_diurno decimal(10,2) not null check(vl_diurno > 0),
vl_pernoite decimal(10,2) not null check(vl_pernoite > 0)
);

Create table tb_convenio(
id_convenio int auto_increment primary key,
nm_empresa varchar(100) not null,
pc_desconto decimal(5,2) not null
check(pc_desconto >= 0)
);

Create table tb_contrato(
id_contrato int auto_increment primary key,
id_cliente int not null,
tipo_contrato varchar(15) not null
check(tipo_contrato in ('regular', 'juridico', 'evento')),
nr_vagas int not null check(nr_vagas > 0),
dt_inicio date not null,
dt_fim date not null,
forma_pagamento varchar(15) not null check(forma_pagamento in ('a_vista', 'parcelado')),
nr_parcelas int not null default 1 check(nr_parcelas > 0),
vl_total decimal(10,2) not null check(vl_total >= 0),
status_contrato varchar(15) not null default 'ativo'
check(status_contrato in ('ativo', 'inativo')),
foreign key (id_cliente) references tb_cliente(id_cliente),
check(dt_fim >= dt_inicio)
);

Create table tb_contrato_vaga(
id_contrato_vaga int auto_increment primary key,
id_contrato int not null,
id_vaga int not null,
periodo varchar(10) not null check(periodo in ('diurno', 'pernoite')),
foreign key (id_contrato) references tb_contrato(id_contrato),
foreign key (id_vaga) references tb_vaga(id_vaga)
);

Create table tb_mensalidade(
id_mensalidade int auto_increment primary key,
id_contrato int not null,
nr_parcela int not null check(nr_parcela > 0),
dt_vencimento date not null,
dt_pagamento date,
vl_parcela decimal(10,2) not null check(vl_parcela >= 0),
status_pagamento varchar(15) not null default 'nao_pago'
check(status_pagamento in ('pago', 'nao_pago')),
foreign key (id_contrato) references tb_contrato(id_contrato)
);

Create table tb_uso_avulso(
id_uso_avulso int auto_increment primary key,
id_veiculo int not null,
id_vaga int not null,
id_convenio int,
periodo varchar(10) not null check(periodo in ('diurno', 'pernoite')),
dt_entrada datetime not null,
dt_saida datetime,
comprovante_convenio boolean not null default false,
vl_cobrado decimal(10,2) not null default 0.00 check(vl_cobrado >= 0),
foreign key (id_veiculo) references tb_veiculo(id_veiculo),
foreign key (id_vaga) references tb_vaga(id_vaga),
foreign key (id_convenio) references tb_convenio(id_convenio),
check(dt_saida is null or dt_saida >= dt_entrada)
);

Create table contratos_finalizados(
id_contrato_finalizado int auto_increment primary key,
id_contrato_original int not null unique,
id_cliente int not null,
tipo_contrato varchar(15) not null,
nr_vagas int not null,
dt_inicio date not null,
dt_fim date not null,
forma_pagamento varchar(15) not null,
nr_parcelas int not null,
vl_total decimal(10,2) not null,
dt_arquivamento datetime not null,
foreign key (id_cliente) references tb_cliente(id_cliente)
);

Create table Historico_Precos(
id_historico_precos int auto_increment primary key,
id_vaga int not null,
periodo_alterado varchar(10) not null check(periodo_alterado in ('diurno', 'pernoite')),
preco_antigo decimal(10,2) not null check(preco_antigo >= 0),
preco_novo decimal(10,2) not null check(preco_novo >= 0),
usuario varchar(100) not null,
dt_alteracao datetime not null,
foreign key (id_vaga) references tb_vaga(id_vaga)
);
