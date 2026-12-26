# helpdesk-sql

Banco de dados MySQL de um sistema de chamados de Help Desk, com consultas de análise, view, stored procedure, trigger e testes de qualidade de dados.

Projeto criado para praticar SQL, unindo experiência em Suporte Técnico com estudos de QA.

## Tecnologias
- MySQL 8
- MySQL Workbench
- Git e GitHub

## Estrutura do banco
![Diagrama do banco](diagrama.png)

- **usuarios**: quem abre os chamados
- **tecnicos**: quem atende (N1, N2, N3) e se está ativo
- **categorias**: tipo do problema e SLA em horas
- **chamados**: registro principal, ligado às três tabelas por chaves estrangeiras

Os nomes de usuários e técnicos são fictícios, inspirados no universo de Cyberpunk.

## Como executar
Rode os scripts no MySQL nesta ordem:
1. `01_schema.sql`: cria o banco e as tabelas
2. `02_seed.sql`: insere os dados de exemplo
3. `03_queries.sql`: consultas de análise
4. `04_views.sql`: view, stored procedure e trigger
5. `05_data_quality.sql`: testes de qualidade de dados

## O que o projeto demonstra
- Modelagem relacional com PRIMARY KEY, FOREIGN KEY, UNIQUE, NOT NULL, ENUM e DEFAULT
- Consultas com WHERE, ORDER BY, LIKE, IN, IS NULL
- INNER JOIN e LEFT JOIN, GROUP BY, HAVING, subconsultas e CASE
- Cálculo de tempo de resolução e de SLA com TIMESTAMPDIFF
- View, stored procedure e trigger
- Testes de qualidade de dados com relatório PASSOU/FALHOU
- Documentação de erros encontrados, com causa e correção

## Testes de qualidade de dados
O arquivo `05_data_quality.sql` tem 8 testes. Cada um procura uma situação que não deveria existir: se a consulta volta vazia, o teste passa.

| Teste | O que verifica | Resultado |
| --- | --- | --- |
| DQ1 | Chamado resolvido antes de ser aberto | FALHOU (E5) |
| DQ2 | Chamado resolvido ou fechado sem data de resolução | FALHOU (E6) |
| DQ3 | Chamado em andamento sem técnico | FALHOU (E7) |
| DQ4 | Chamado aberto que já tem data de resolução | PASSOU |
| DQ5 | Chamado pendente com técnico inativo | PASSOU |
| DQ6 | E-mail sem @ | PASSOU |
| DQ7 | Setor fora da lista de setores válidos | FALHOU (E3) |
| DQ8 | Nome com espaço sobrando no começo ou no fim | FALHOU (E4) |

Os testes que falham encontraram exatamente os erros listados em "Erros documentados".

Resultado do relatório consolidado, no final do arquivo:

```text
teste                              falhas  resultado
DQ1 resolvido antes de abrir            1  FALHOU
DQ2 resolvido sem data                  1  FALHOU
DQ3 em andamento sem técnico            1  FALHOU
DQ4 aberto com data de resolução        0  PASSOU
DQ5 técnico inativo com pendente        0  PASSOU
DQ6 e-mail sem @                        0  PASSOU
DQ7 setor inválido                      1  FALHOU
DQ8 nome com espaço sobrando            1  FALHOU
```

## Exemplos de consultas
As 11 consultas estão em `03_queries.sql`. Três delas:

### P5: chamados com nomes de usuário, técnico e categoria
O `LEFT JOIN` mantém os chamados que ainda não têm técnico. A consulta retorna 20 linhas; com `INNER JOIN` no técnico, seriam só 16.

```sql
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
```

Trecho do resultado (4 das 20 linhas):

| id | titulo | usuario | tecnico | categoria | status |
| --- | --- | --- | --- | --- | --- |
| 11 | Erro ao gerar boleto no ERP | Lucyna Kushinada | Hanako Arasaka | Software | Resolvido |
| 12 | Teclado com teclas falhando | Roman Carax | Sem técnico | Hardware | Aberto |
| 13 | Criar usuário para novo colaborador | Johnny Silverhand | Hanako Arasaka | Acesso | Em andamento |
| 14 | Outlook não sincroniza | Misty Olszewski | Sem técnico | Software | Aberto |

### P6: quantidade de chamados por técnico
Inclui quem não tem nenhum chamado.

```sql
SELECT t.nome, t.nivel, COUNT(c.id) AS total_chamados
FROM tecnicos t
LEFT JOIN chamados c ON c.tecnico_id = t.id
GROUP BY t.id, t.nome, t.nivel
ORDER BY total_chamados DESC;
```

| nome | nivel | total_chamados |
| --- | --- | --- |
| Rache Bartmoss | N1 | 6 |
| Arabella Murphy | N1 | 4 |
| Alt Cunningham | N2 | 3 |
| Hanako Arasaka | N3 | 3 |
| Song So Mi | N1 | 0 |

### P11: técnicos que nunca receberam chamado
O filtro `IS NOT NULL` é necessário: sem ele, a consulta volta vazia.

```sql
SELECT nome, nivel, ativo
FROM tecnicos
WHERE id NOT IN (
    SELECT tecnico_id
    FROM chamados
    WHERE tecnico_id IS NOT NULL
);
```

| nome | nivel | ativo |
| --- | --- | --- |
| Song So Mi | N1 | 0 |

## Erros documentados
O projeto mantém de propósito alguns erros, para mostrar como foram identificados e qual seria a correção.

| ID | Arquivo | Erro | Efeito | Como foi detectado | Correção |
| --- | --- | --- | --- | --- | --- |
| E1 | `03_queries.sql` | Falta a linha `USE helpdesk;` no início | Numa sessão nova, a primeira consulta falha com o erro 1046 (No database selected) | Execução numa sessão nova | Adicionar `USE helpdesk;` no topo do arquivo |
| E3 | `02_seed.sql` | Setor digitado como `Comtabilidade` | `WHERE setor = 'Contabilidade'` não encontra a usuária Lucyna Kushinada | Teste DQ7 | Corrigir para `Contabilidade` |
| E4 | `02_seed.sql` | Espaço no final de `'Panam Palmer '` | `WHERE nome = 'Panam Palmer'` pode não encontrar o registro | Teste DQ8 | Remover o espaço, ou usar `TRIM()` |
| E5 | `02_seed.sql` | Chamado "Antivírus desatualizado" resolvido antes de ser aberto | Tempo de resolução negativo, que distorce a média de Software | Teste DQ1 | Corrigir a data de resolução |
| E6 | `02_seed.sql` | Chamado "Mouse sem fio sem resposta" resolvido sem data de resolução | Fica de fora do cálculo de tempo médio | Teste DQ2 | Preencher a data de resolução |
| E7 | `02_seed.sql` | Chamado "Ramal telefônico mudo" em andamento sem técnico | Ninguém é responsável pelo chamado | Teste DQ3 | Atribuir um técnico |

## Autor
Rafael Rodrigues - [GitHub](https://github.com/RafaelRiquelmy)
