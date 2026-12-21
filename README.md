# helpdesk-sql

Banco de dados MySQL de um sistema de chamados de Help Desk, com consultas de análise, view, stored procedure, trigger e testes de qualidade de dados.

Projeto criado para praticar SQL, unindo experiência em Suporte Técnico com estudos de QA.

## Tecnologias
- MySQL 8
- MySQL Workbench
- Git

## Estrutura do banco
- **usuarios**: quem abre os chamados
- **tecnicos**: quem atende (N1, N2, N3)
- **categorias**: tipo do problema e SLA em horas
- **chamados**: registro principal, ligado às três tabelas por chaves estrangeiras

## Como executar
Rode os scripts no MySQL nesta ordem:
1. `01_schema.sql`: cria o banco e as tabelas
2. `02_seed.sql`: insere os dados de exemplo (nomes fictícios)
3. `03_queries.sql`: consultas de análise
4. `04_views.sql`: view, stored procedure e trigger
5. `05_data_quality.sql`: testes de qualidade de dados

## Erros documentados
O projeto mantém de propósito alguns erros, para mostrar como foram identificados e qual seria a correção.

| ID | Arquivo | Erro | Efeito | Correção |
| --- | --- | --- | --- | --- |
| E1 | `03_queries.sql` | Falta a linha `USE helpdesk;` no início | Numa sessão nova, a primeira consulta falha com o erro 1046 (No database selected) | Adicionar `USE helpdesk;` no topo do arquivo |
| E2 | `04_views.sql` | Os comentários dos `CALL` citam os técnicos errados | O código funciona, mas a documentação engana quem lê: o técnico 1 é Rache Bartmoss e o técnico 5 é Song So Mi | Corrigir os nomes nos comentários |
| E3 | `02_seed.sql` | Setor digitado como `Comtabilidade` | `WHERE setor = 'Contabilidade'` não encontra a usuária Lucyna Kushinada | Corrigir para `Contabilidade` |
| E4 | `02_seed.sql` | Espaço no final de `'Panam Palmer '` | `WHERE nome = 'Panam Palmer'` não encontra o registro | Remover o espaço, ou usar `TRIM()` na consulta |
| E5 | `02_seed.sql` | Chamado "Antivírus desatualizado" resolvido antes de ser aberto | Tempo de resolução negativo, que distorce a média | Erro proposital de dados, para ser detectado no `05_data_quality.sql` |
| E6 | `02_seed.sql` | Chamado "Mouse sem fio sem resposta" resolvido sem data de resolução | Fica de fora do cálculo de tempo médio | Erro proposital de dados, para ser detectado no `05_data_quality.sql` |
| E7 | `02_seed.sql` | Chamado "Ramal telefônico mudo" em andamento sem técnico | Ninguém é responsável pelo chamado | Erro proposital de dados, para ser detectado no `05_data_quality.sql` |

## Autor
Rafael Rodrigues - [GitHub](https://github.com/RafaelRiquelmy)
