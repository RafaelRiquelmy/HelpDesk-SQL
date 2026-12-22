-- 02_seed.sql
-- Dados de exemplo (fictícios) para o banco helpdesk
USE helpdesk;

-- ERROS DOCUMENTADOS NOS DADOS DE USUÁRIOS:
-- (E3) Lucyna Kushinada: setor digitado como 'Comtabilidade' (o certo é 'Contabilidade').
--      Uma consulta WHERE setor = 'Contabilidade' não encontra essa usuária.
-- (E4) 'Panam Palmer ' tem um espaço no final do nome.
--      Uma consulta WHERE nome = 'Panam Palmer' não encontra o registro.
insert into usuarios (nome, email, setor) values
('Johnny Silverhand',	'johnny.silverhand@arasaka.com',	'Financeiro'),
('David Martinez',	'david.martinez@arasaka.com',	'Financeiro'),
('Lucyna Kushinada',	'lucyna.kushinada@arasaka.com',	'Comtabilidade'),
('Misty Olszewski',	'mistyolszewski@arasaka.com', 'RH'),
('Judy Alvarez',    'judy.alvarez@arasaka.com',    'Comercial'),
('Panam Palmer ',   'panam.palmer@arasaka.com',   'Comercial'),
('Adam Smasher', 'adam.smasher@arasaka.com', 'Marketing'),
('Weak Kingsley',  'weak.kingsley@arasaka.com',  'Logística'),
('Talia Yang','talia.yang@arasaka.com',	'RH'),
('Roman Carax',   'roman.carax@gmail.com',     NULL);

insert into tecnicos (nome, nivel, ativo) values
('Rache Bartmoss',  'N1', TRUE),
('Alt Cunningham',   'N2', TRUE),
('Arabella Murphy',   'N1', TRUE),
('Hanako Arasaka', 'N3', TRUE),
('Song So Mi',   'N1', FALSE);

insert into categorias (nome, sla_horas) values
('Hardware', 24),
('Rede',      8),
('Software', 16),
('Acesso',    4);

INSERT INTO chamados
(titulo, usuario_id, tecnico_id, categoria_id, prioridade, status, aberto_em, resolvido_em) VALUES
('Computador não liga',                 1, 1, 1, 'Alta',    'Resolvido',    '2026-11-03 09:15:00', '2026-11-03 11:40:00'),
('Sem acesso à internet',               2, 2, 2, 'Critica', 'Resolvido',    '2026-11-04 08:05:00', '2026-11-04 09:00:00'),
('Excel travando ao abrir planilha',    3, 1, 3, 'Media',   'Fechado',      '2026-11-05 14:20:00', '2026-11-06 10:00:00'),
('Reset de senha do e-mail',            4, 1, 4, 'Baixa',   'Resolvido',    '2026-11-06 10:30:00', '2026-11-06 10:45:00'),
('Impressora não imprime',              5, 3, 1, 'Media',   'Resolvido',    '2026-11-10 13:00:00', '2026-11-12 16:30:00'),
('VPN não conecta',                     6, 2, 2, 'Alta',    'Resolvido',    '2026-11-12 09:40:00', '2026-11-12 15:10:00'),
('Instalar Power BI',                   7, 3, 3, 'Baixa',   'Fechado',      '2026-11-14 11:00:00', '2026-11-18 09:00:00'),
('Acesso à pasta do financeiro',        2, 4, 4, 'Media',   'Resolvido',    '2026-11-17 15:25:00', '2026-11-18 08:50:00'),
('Monitor piscando',                    8, 1, 1, 'Baixa',   'Resolvido',    '2026-11-19 10:10:00', '2026-11-21 17:00:00'),
('Wi-Fi lento na sala de reuniões',     9, 2, 2, 'Media',   'Em andamento', '2026-11-24 09:00:00', NULL),
('Erro ao gerar boleto no ERP',         3, 4, 3, 'Critica', 'Resolvido',    '2026-11-25 08:30:00', '2026-11-25 12:00:00'),
('Teclado com teclas falhando',        10, NULL, 1, 'Baixa', 'Aberto',      '2026-12-01 14:00:00', NULL),
('Criar usuário para novo colaborador', 1, 4, 4, 'Alta',    'Em andamento', '2026-12-02 09:30:00', NULL),
('Outlook não sincroniza',              4, NULL, 3, 'Media', 'Aberto',      '2026-12-03 11:15:00', NULL),
('Cabo de rede rompido',                6, 3, 2, 'Alta',    'Resolvido',    '2026-12-04 10:00:00', '2026-12-04 11:30:00'),
('Notebook superaquecendo',             7, 1, 1, 'Media',   'Em andamento', '2026-12-05 16:40:00', NULL),
('Liberar acesso ao sistema de RH',     9, NULL, 4, 'Media', 'Aberto',      '2026-12-07 08:20:00', NULL),

-- ATENÇÃO: as 3 linhas abaixo têm erros PROPOSITAIS.
-- Elas existem para serem encontradas no 05_data_quality.sql (qualidade de dados).
('Antivírus desatualizado',             5, 3, 3, 'Baixa',   'Resolvido',    '2026-12-03 10:00:00', '2026-12-02 09:00:00'),
('Mouse sem fio sem resposta',          8, 1, 1, 'Baixa',   'Resolvido',    '2026-12-04 15:00:00', NULL),
('Ramal telefônico mudo',              10, NULL, 2, 'Media', 'Em andamento', '2026-12-06 13:00:00', NULL);
