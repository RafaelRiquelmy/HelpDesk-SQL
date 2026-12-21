-- 05_data_quality.sql
-- Testes de qualidade de dados. Cada consulta deve retornar 0 linhas.
USE helpdesk;

-- DQ1: chamado resolvido antes de ser aberto
SELECT id, titulo, aberto_em, resolvido_em
FROM chamados
WHERE resolvido_em < aberto_em;

-- DQ2: chamado Resolvido ou Fechado sem data de resolução
SELECT id, titulo, status, resolvido_em
FROM chamados
WHERE status IN ('Resolvido', 'Fechado')
  AND resolvido_em IS NULL;

-- DQ3: chamado Em andamento sem técnico
SELECT id, titulo, status, tecnico_id
FROM chamados
WHERE status = 'Em andamento'
  AND tecnico_id IS NULL;

-- DQ4: chamado Aberto que já tem data de resolução
SELECT id, titulo, status, resolvido_em
FROM chamados
WHERE status = 'Aberto'
  AND resolvido_em IS NOT NULL;

-- DQ5: chamado pendente atribuído a técnico inativo
SELECT c.id, c.titulo, t.nome, t.ativo
FROM chamados c
INNER JOIN tecnicos t ON c.tecnico_id = t.id
WHERE t.ativo = FALSE
  AND c.status IN ('Aberto', 'Em andamento');

-- DQ6: e-mail sem @
SELECT id, nome, email
FROM usuarios
WHERE email NOT LIKE '%@%';

-- DQ7: setor fora da lista de setores válidos (pega o erro E3)
SELECT id, nome, setor
FROM usuarios
WHERE setor IS NOT NULL
  AND setor NOT IN ('Financeiro', 'Contabilidade', 'RH', 'Comercial', 'Marketing', 'Logística');

-- DQ8: nome com espaço sobrando no começo ou no fim (pega o erro E4)
SELECT id, CONCAT('[', nome, ']') AS nome_com_marcadores
FROM usuarios
WHERE CHAR_LENGTH(nome) <> CHAR_LENGTH(TRIM(nome));

-- Relatório consolidado dos testes de qualidade
SELECT teste,
       falhas,
       CASE WHEN falhas = 0 THEN 'PASSOU' ELSE 'FALHOU' END AS resultado
FROM (
    SELECT 'DQ1 resolvido antes de abrir' AS teste, COUNT(*) AS falhas
    FROM chamados WHERE resolvido_em < aberto_em
    UNION ALL
    SELECT 'DQ2 resolvido sem data', COUNT(*)
    FROM chamados WHERE status IN ('Resolvido', 'Fechado') AND resolvido_em IS NULL
    UNION ALL
    SELECT 'DQ3 em andamento sem técnico', COUNT(*)
    FROM chamados WHERE status = 'Em andamento' AND tecnico_id IS NULL
    UNION ALL
    SELECT 'DQ4 aberto com data de resolução', COUNT(*)
    FROM chamados WHERE status = 'Aberto' AND resolvido_em IS NOT NULL
    UNION ALL
    SELECT 'DQ5 técnico inativo com pendente', COUNT(*)
    FROM chamados c INNER JOIN tecnicos t ON c.tecnico_id = t.id
    WHERE t.ativo = FALSE AND c.status IN ('Aberto', 'Em andamento')
    UNION ALL
    SELECT 'DQ6 e-mail sem @', COUNT(*)
    FROM usuarios WHERE email NOT LIKE '%@%'
    UNION ALL
    SELECT 'DQ7 setor inválido', COUNT(*)
    FROM usuarios WHERE setor IS NOT NULL
      AND setor NOT IN ('Financeiro', 'Contabilidade', 'RH', 'Comercial', 'Marketing', 'Logística')
    UNION ALL
    SELECT 'DQ8 nome com espaço sobrando', COUNT(*)
    FROM usuarios WHERE CHAR_LENGTH(nome) <> CHAR_LENGTH(TRIM(nome))
) AS testes;