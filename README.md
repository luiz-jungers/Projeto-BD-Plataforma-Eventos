# Plataforma de Gestão de Eventos e Ingressos💻

## Descrição do Projeto
Projeto desenvolvido para a disciplina de Banco de Dados, com o objetivo de criar um banco de dados para gerenciar eventos e a venda de ingressos.

O sistema permite cadastrar organizadores, eventos, locais, participantes, lotes de ingressos, pedidos e pagamentos. Também conta com recursos para controlar a disponibilidade de ingressos, registrar alterações nos preços dos lotes e consultar informações por meio de consultas SQL.

**Objetivo:** aplicar na prática os conceitos de modelagem e desenvolvimento de bancos de dados relacionais, utilizando comandos SQL e recursos do MySQL.

## Integrantes do Grupo
- Luiz Arthur da Silva Jungers Franco **(RGM: 11261100606)**
- Vítor Yuji Gunji **(RGM: 11261100679)**
- Renato Monteiro dos Santos Filho **(RGM: 11261106284)**

## Ambiente Utilizado
- **SGBD:** MySQL 8.0.46
- **Ferramenta:** MySQL Workbench

## Ordem de Execução dos Scripts

1. **01_ddl_estrutura.sql:** Executa a criação do banco de dados (schema) e de todas as tabelas necessárias para estruturar o projeto.

2. **02_dml_carga.sql:** Realiza a inserção dos dados iniciais nas tabelas, preenchendo o banco de dados com registros necessários para testar e utilizar as funcionalidades desenvolvidas.

3. **03_objetos_prog.sql:** Cria os objetos programáveis do banco de dados, incluindo Views, Functions, Procedures e Triggers, responsáveis por executar operações específicas e automatizar determinados processos.

4. **04_dql_consultas.sql:** Executa as consultas SQL para recuperar e apresentar as informações armazenadas, permitindo visualizar os resultados e relatórios utilizados para analisar os dados do sistema.

## Justificativa dos Índices Criados
- `idx_evento_data_status`: criado nas colunas `(data_inicio, status)`
 da tabela `evento` para acelerar buscas de eventos futuros ativos
 na tela inicial.
- `idx_pedido_participante`: criado na coluna `id_participante` da
 tabela `pedido` para otimizar o histórico de compras 


Link video Modelagem: https://drive.google.com/file/d/1_qlS_p3BJAOPhDqjgW6CA8Nz6kWawzYj/view

Link vídeo Execução Scripts: https://drive.google.com/file/d/10q9FC_TtlL-Bsh1KNPMlrtTqfdhOy7Jd/view?usp=sharing
