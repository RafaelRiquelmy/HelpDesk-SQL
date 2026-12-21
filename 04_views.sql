-- 04_views.sql
-- View, stored procedure e trigger do banco helpdesk
USE helpdesk;

-- View: painel com todos os chamados pendentes
DROP VIEW IF EXISTS painel_chamados_pendentes;

CREATE VIEW painel_chamados_pendentes AS
SELECT c.id,
       c.titulo,
       u.nome AS usuario,
       u.setor,
       COALESCE(t.nome, 'Sem técnico') AS tecnico,
       cat.nome AS categoria,
       c.prioridade,
       c.status,
       c.aberto_em
FROM chamados c
INNER JOIN usuarios   u   ON c.usuario_id   = u.id
LEFT  JOIN tecnicos   t   ON c.tecnico_id   = t.id
INNER JOIN categorias cat ON c.categoria_id = cat.id
WHERE c.status IN ('Aberto', 'Em andamento');

SELECT * FROM painel_chamados_pendentes ORDER BY prioridade DESC;
SELECT * FROM painel_chamados_pendentes WHERE tecnico = 'Sem técnico';

-- Procedure: lista os chamados de um técnico
DROP PROCEDURE IF EXISTS chamados_do_tecnico;

DELIMITER $$

CREATE PROCEDURE chamados_do_tecnico(IN p_tecnico_id INT)
BEGIN
    SELECT c.id, c.titulo, c.prioridade, c.status, c.aberto_em
    FROM chamados c
    WHERE c.tecnico_id = p_tecnico_id
    ORDER BY c.aberto_em DESC;
END $$

DELIMITER ;

-- ERRO DOCUMENTADO (E2): os comentários das duas linhas abaixo citam os técnicos errados.
-- Pelo 02_seed.sql, o técnico 1 é Rache Bartmoss (Hanako Arasaka é o 4)
-- e o técnico 5 é Song So Mi, a técnica inativa (Alt Cunningham é a 2).
-- Os comandos funcionam; só os comentários estão errados.
CALL chamados_do_tecnico(1);  -- chamados da Hanako Arasaka
CALL chamados_do_tecnico(5);  -- Alt Cunningham: resultado vazio

-- Trigger: preenche resolvido_em quando o chamado é resolvido
DROP TRIGGER IF EXISTS trg_preenche_resolvido_em;

DELIMITER $$

CREATE TRIGGER trg_preenche_resolvido_em
BEFORE UPDATE ON chamados
FOR EACH ROW
BEGIN
    IF NEW.status = 'Resolvido'
       AND OLD.status <> 'Resolvido'
       AND NEW.resolvido_em IS NULL THEN
        SET NEW.resolvido_em = NOW();
    END IF;
END $$

DELIMITER ;