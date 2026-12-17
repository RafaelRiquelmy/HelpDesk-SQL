-- 01_schema.sql
-- Cria o banco do projeto helpdesk-sql

DROP DATABASE IF EXISTS helpdesk;
CREATE DATABASE helpdesk;
USE helpdesk;

CREATE TABLE usuarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    setor VARCHAR(50),
    criado_em DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE tecnicos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    nivel ENUM('N1', 'N2', 'N3') NOT NULL DEFAULT 'N1',
    ativo BOOLEAN NOT NULL DEFAULT TRUE
);

create table categorias (
id int auto_increment primary key,
nome varchar (50) not null unique,
sla_horas int not null
);

create table chamados (
id int auto_increment primary key,
titulo varchar (150) not null, 
descricao text,
usuario_id int not null,
tecnico_id int,
categoria_id int not null,
prioridade enum('Baixa', 'Media', 'Alta', 'Critica') not null default 'Media',
status enum('Aberto', 'Em andamento', 'Resolvido', 'Fechado') not null default 'Aberto',
aberto_em datetime not null default current_timestamp,
resolvido_em datetime,

constraint fk_chamado_usuario
	foreign key (usuario_id) references usuarios(id),
constraint fk_chamado_tecnicos
	foreign key (tecnico_id) references tecnicos(id),
constraint fk_chamado_categoria
	foreign key (categoria_id) references categorias(id)
);