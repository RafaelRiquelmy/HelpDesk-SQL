-- 03_queries.sql
-- Consultas de análise do banco helpdesk
--
-- ERRO DOCUMENTADO (E1): este arquivo não tem a linha USE helpdesk;
-- Rodado numa sessão nova do Workbench, a primeira consulta falha com:
--   Error Code 1046: No database selected
-- Correção: adicionar USE helpdesk; antes das consultas,
-- ou selecionar o banco com duplo clique no painel Schemas.


-- ============================================================
-- NÍVEL BÁSICO
-- ============================================================

-- P1: chamados pendentes, do mais urgente ao menos urgente
-- Esperado: 7 linhas
SELECT id, titulo, prioridade, status, aberto_em
FROM chamados
WHERE status IN ('Aberto', 'Em andamento')
ORDER BY prioridade DESC, aberto_em ASC;

-- P2: chamados abertos em dezembro de 2026
-- Esperado: 9 linhas
SELECT id, titulo, aberto_em
FROM chamados
WHERE aberto_em >= '2026-12-01'
  AND aberto_em <  '2027-01-01';

-- P3: usuários com e-mail do Gmail
-- Esperado: 1 linha (Roman Carax)
SELECT nome, email
FROM usuarios
WHERE email LIKE '%@gmail.com';

-- P4: usuários sem setor cadastrado
-- Esperado: 1 linha (Roman Carax)
SELECT nome, email
FROM usuarios
WHERE setor IS NULL;


-- ============================================================
-- NÍVEL INTERMEDIÁRIO: JOINs E AGRUPAMENTOS
-- ============================================================

-- P5: todos os chamados com nomes de usuário, técnico e categoria
-- Esperado: 20 linhas (com INNER JOIN no técnico seriam só 16)
SELECT c.id,
       c.titulo,
       u.nome AS usuario,
       COALESCE(t.nome, 'Sem técnico') AS tecnico,
       cat.nome AS categoria,
       c.status
FROM chamados c
INNER JOIN usuarios   u   ON c.usuario_id   = u.id
LEFT  JOIN tecnicos   t   ON c.tecnico_id   = t.id
INNER JOIN categorias cat ON c.categoria_id = cat.id
ORDER BY c.id;

-- P6: quantidade de chamados por técnico (inclusive quem tem zero)
-- Esperado: Rache Bartmoss 6, Arabella Murphy 4, Alt Cunningham 3,
--           Hanako Arasaka 3, Song So Mi 0
SELECT t.nome, t.nivel, COUNT(c.id) AS total_chamados
FROM tecnicos t
LEFT JOIN chamados c ON c.tecnico_id = t.id
GROUP BY t.id, t.nome, t.nivel
ORDER BY total_chamados DESC;

-- P7: chamados sem técnico atribuído
-- Esperado: 4 linhas
SELECT id, titulo, status, aberto_em
FROM chamados
WHERE tecnico_id IS NULL;

-- P8: categorias com mais de 4 chamados
-- Esperado: Hardware 6, Rede 5, Software 5
SELECT cat.nome, COUNT(*) AS total
FROM chamados c
INNER JOIN categorias cat ON c.categoria_id = cat.id
GROUP BY cat.id, cat.nome
HAVING COUNT(*) > 4
ORDER BY total DESC;


-- ============================================================
-- NÍVEL AVANÇADO
-- ============================================================

-- P9: tempo médio de resolução por categoria, em horas
-- Esperado: 4 linhas. A média de Software sai distorcida pelo erro E5
-- (chamado resolvido antes de ser aberto, com tempo negativo).
SELECT cat.nome,
       COUNT(*) AS resolvidos,
       ROUND(AVG(TIMESTAMPDIFF(MINUTE, c.aberto_em, c.resolvido_em)) / 60, 1) AS media_horas
FROM chamados c
INNER JOIN categorias cat ON c.categoria_id = cat.id
WHERE c.resolvido_em IS NOT NULL
GROUP BY cat.id, cat.nome
ORDER BY media_horas DESC;

-- P10: situação de cada chamado em relação ao SLA da categoria
-- O resultado muda conforme o dia, por causa do NOW().
SELECT c.id,
       c.titulo,
       cat.nome AS categoria,
       cat.sla_horas,
       TIMESTAMPDIFF(HOUR, c.aberto_em, COALESCE(c.resolvido_em, NOW())) AS horas_gastas,
       CASE
           WHEN TIMESTAMPDIFF(HOUR, c.aberto_em, COALESCE(c.resolvido_em, NOW())) > cat.sla_horas
               THEN 'Fora do SLA'
           ELSE 'Dentro do SLA'
       END AS situacao_sla
FROM chamados c
INNER JOIN categorias cat ON c.categoria_id = cat.id
ORDER BY situacao_sla, horas_gastas DESC;

-- P11: técnicos que nunca receberam chamado (subconsulta)
-- Esperado: 1 linha (Song So Mi)
-- O filtro IS NOT NULL é obrigatório: sem ele, o NOT IN encontra um NULL
-- na lista e a consulta volta vazia.
SELECT nome, nivel, ativo
FROM tecnicos
WHERE id NOT IN (
    SELECT tecnico_id
    FROM chamados
    WHERE tecnico_id IS NOT NULL
);
