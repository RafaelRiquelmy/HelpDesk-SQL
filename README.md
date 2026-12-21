# helpdesk-sql

Banco de dados MySQL de um sistema de chamados de Help Desk, com consultas de análise, view, stored procedure, trigger e testes de qualidade de dados.

Projeto criado para praticar SQL, unindo experiência em Suporte Técnico com estudos de QA.

## Tecnologias
- MySQL 8
- MySQL Workbench
- Git e GitHub

## Estrutura do banco
<!-- Salve o diagrama do banco como diagrama.png na raiz do projeto -->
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

<!-- Cole aqui o print do relatório consolidado: ![Relatório de testes](img/relatorio-testes.png) -->

## Exemplos de consultas
<!-- Cole aqui 2 ou 3 consultas do 03_queries.sql com o print do resultado.
     Sugestões: P5 (LEFT JOIN), P6 (GROUP BY com técnico sem chamados) e P11 (subconsulta). -->

## Erros documentados
O projeto mantém de propósito alguns erros, para mostrar como foram identificados e qual seria a correção.

| ID | Arquivo | Erro | Efeito | Como foi detectado | Correção |
| --- | --- | --- | --- | --- | --- |
| E1 | `03_queries.sql` | Falta a linha `USE helpdesk;` no início | Numa sessão nova, a primeira consulta falha com o erro 1046 (No database selected) | Execução numa sessão nova | Adicionar `USE helpdesk;` no topo do arquivo |
| E2 | `04_views.sql` | Os comentários dos `CALL` citam os técnicos errados | O código funciona, mas a documentação engana quem lê: o técnico 1 é Rache Bartmoss e o técnico 5 é Song So Mi | Revisão do código comparando com o `02_seed.sql` | Corrigir os nomes nos comentários |
| E3 | `02_seed.sql` | Setor digitado como `Comtabilidade` | `WHERE setor = 'Contabilidade'` não encontra a usuária Lucyna Kushinada | Teste DQ7 | Corrigir para `Contabilidade` |
| E4 | `02_seed.sql` | Espaço no final de `'Panam Palmer '` | `WHERE nome = 'Panam Palmer'` pode não encontrar o registro | Teste DQ8 | Remover o espaço, ou usar `TRIM()` |
| E5 | `02_seed.sql` | Chamado "Antivírus desatualizado" resolvido antes de ser aberto | Tempo de resolução negativo, que distorce a média de Software | Teste DQ1 | Corrigir a data de resolução |
| E6 | `02_seed.sql` | Chamado "Mouse sem fio sem resposta" resolvido sem data de resolução | Fica de fora do cálculo de tempo médio | Teste DQ2 | Preencher a data de resolução |
| E7 | `02_seed.sql` | Chamado "Ramal telefônico mudo" em andamento sem técnico | Ninguém é responsável pelo chamado | Teste DQ3 | Atribuir um técnico |

## O que aprendi
<!-- Escreva com suas palavras. Exemplos de temas:
     - a diferença entre INNER JOIN e LEFT JOIN, e como um JOIN errado some com dados sem dar erro
     - por que NOT IN com NULL na lista devolve resultado vazio
     - por que um teste que falha também é um resultado útil -->

## Autor
Rafael Rodrigues - [GitHub](https://github.com/RafaelRiquelmy)
