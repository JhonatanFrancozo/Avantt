-- ============================================================
-- MASSA DE DADOS - SISTEMA DE GERENCIAMENTO DE PROJETOS E TAREFAS
-- Compatível com o schema apresentado (MySQL 8+).
--
-- COMO UTILIZAR:
-- 1. Execute primeiro o script de criação do banco/tabelas e os
--    INSERTS básicos de perfil, status_tarefa, prioridade e tag.
-- 2. Execute este arquivo em seguida.
--
-- IMPORTANTE:
-- - São criados somente usuários Administradores e Gerentes.
-- - As tarefas são atribuídas somente aos usuários Gerentes/Admins criados.

-- na Linha 234 começa os insets de tarefas, quando forem cadastrados os devs apartir do token deve ser aletado 
-- o ID do responsavel a tarefa 
-- ============================================================

USE sistema_gestao;

START TRANSACTION;

-- ------------------------------------------------------------
-- 1. ORGANIZAÇÕES
-- ------------------------------------------------------------
INSERT INTO organizacao
(nome_fantasia, razao_social, cnpj, contato, email, telefone)
VALUES
('Nexa Digital', 'Nexa Digital Tecnologia LTDA', '44.444.444/0001-44',
 'Mariana Costa', 'contato@nexadigital.com.br', '(11) 94444-4444'),
('Orbit Sistemas', 'Orbit Sistemas LTDA', '55.555.555/0001-55',
 'Rafael Mendes', 'contato@orbitsistemas.com.br', '(11) 95555-5555'),
('InovaTech', 'InovaTech Soluções LTDA', '66.666.666/0001-66',
 'Camila Rocha', 'contato@inovatech.com.br', '(11) 96666-6666'),
('Ponto Ágil', 'Ponto Ágil Consultoria LTDA', '77.777.777/0001-77',
 'Eduardo Lima', 'contato@pontoagil.com.br', '(11) 97777-7777');

-- ------------------------------------------------------------
-- 2. USUÁRIOS
-- Apenas Administradores e Gerentes.
-- ------------------------------------------------------------
INSERT INTO usuario
(organizacao_id, perfil_id, nome, email, cpf, telefone, cargo, papel, senha)
SELECT o.id, p.id, dados.nome, dados.email, dados.cpf, dados.telefone,
       dados.cargo, dados.papel, NULL
FROM (
    SELECT 'Nexa Digital' organizacao, 'Mariana Costa' nome,
           'mariana.costa@nexadigital.com.br' email, '144.111.111-11' cpf,
           '(11) 94444-1001' telefone, 'Administradora' cargo, 'Administrador' papel
    UNION ALL SELECT 'Nexa Digital', 'Felipe Almeida',
           'felipe.almeida@nexadigital.com.br', '144.222.222-22',
           '(11) 94444-1002', 'Gerente de Projetos', 'Gerente'
    UNION ALL SELECT 'Nexa Digital', 'Beatriz Nogueira',
           'beatriz.nogueira@nexadigital.com.br', '144.333.333-33',
           '(11) 94444-1003', 'Gerente de Projetos', 'Gerente'
    UNION ALL SELECT 'Orbit Sistemas', 'Rafael Mendes',
           'rafael.mendes@orbitsistemas.com.br', '155.111.111-11',
           '(11) 95555-1001', 'Administrador', 'Administrador'
    UNION ALL SELECT 'Orbit Sistemas', 'Lucas Ferreira',
           'lucas.ferreira@orbitsistemas.com.br', '155.222.222-22',
           '(11) 95555-1002', 'Gerente de Projetos', 'Gerente'
    UNION ALL SELECT 'Orbit Sistemas', 'Patrícia Gomes',
           'patricia.gomes@orbitsistemas.com.br', '155.333.333-33',
           '(11) 95555-1003', 'Gerente de Projetos', 'Gerente'
    UNION ALL SELECT 'InovaTech', 'Camila Rocha',
           'camila.rocha@inovatech.com.br', '166.111.111-11',
           '(11) 96666-1001', 'Administradora', 'Administrador'
    UNION ALL SELECT 'InovaTech', 'André Carvalho',
           'andre.carvalho@inovatech.com.br', '166.222.222-22',
           '(11) 96666-1002', 'Gerente de Projetos', 'Gerente'
    UNION ALL SELECT 'InovaTech', 'Isabela Martins',
           'isabela.martins@inovatech.com.br', '166.333.333-33',
           '(11) 96666-1003', 'Gerente de Projetos', 'Gerente'
    UNION ALL SELECT 'Ponto Ágil', 'Eduardo Lima',
           'eduardo.lima@pontoagil.com.br', '177.111.111-11',
           '(11) 97777-1001', 'Administrador', 'Administrador'
    UNION ALL SELECT 'Ponto Ágil', 'Renata Oliveira',
           'renata.oliveira@pontoagil.com.br', '177.222.222-22',
           '(11) 97777-1002', 'Gerente de Projetos', 'Gerente'
    UNION ALL SELECT 'Ponto Ágil', 'Thiago Ribeiro',
           'thiago.ribeiro@pontoagil.com.br', '177.333.333-33',
           '(11) 97777-1003', 'Gerente de Projetos', 'Gerente'
) AS dados
JOIN organizacao o ON o.nome_fantasia = dados.organizacao
JOIN perfil p ON p.nome = dados.papel;

-- ------------------------------------------------------------
-- 3. CLIENTES
-- ------------------------------------------------------------
INSERT INTO cliente (organizacao_id, nome, documento, email, telefone)
SELECT o.id, d.nome, d.documento, d.email, d.telefone
FROM (
    SELECT 'Nexa Digital' organizacao, 'Grupo Horizonte' nome,
           '84.111.111/0001-01' documento, 'contato@horizonte.com.br' email,
           '(11) 98811-1001' telefone
    UNION ALL SELECT 'Nexa Digital', 'Clínica Vida Plena',
           '84.111.111/0001-02', 'contato@vidaplena.com.br', '(11) 98811-1002'
    UNION ALL SELECT 'Orbit Sistemas', 'Rede Nova Estação',
           '85.222.222/0001-01', 'contato@novaestacao.com.br', '(11) 98822-1001'
    UNION ALL SELECT 'Orbit Sistemas', 'Logística Express',
           '85.222.222/0001-02', 'contato@logexpress.com.br', '(11) 98822-1002'
    UNION ALL SELECT 'InovaTech', 'Educa Mais',
           '86.333.333/0001-01', 'contato@educamais.com.br', '(11) 98833-1001'
    UNION ALL SELECT 'InovaTech', 'Solar Energia',
           '86.333.333/0001-02', 'contato@solarenergia.com.br', '(11) 98833-1002'
    UNION ALL SELECT 'Ponto Ágil', 'Construtora Vale Verde',
           '87.444.444/0001-01', 'contato@valeverde.com.br', '(11) 98844-1001'
    UNION ALL SELECT 'Ponto Ágil', 'Mercado Central',
           '87.444.444/0001-02', 'contato@mercadocentral.com.br', '(11) 98844-1002'
) d
JOIN organizacao o ON o.nome_fantasia = d.organizacao;

-- ------------------------------------------------------------
-- 4. PROJETOS
-- Dois projetos por organização, com diferentes status e prazos.
-- ------------------------------------------------------------
INSERT INTO projeto
(organizacao_id, criado_por_id, cliente_id, nome, descricao, cor, progresso,
 status, data_inicio, data_fim, horas_estimadas, horas_realizadas)
SELECT o.id, u.id, c.id, d.nome, d.descricao, d.cor, d.progresso,
       d.status, d.inicio, d.fim, d.horas, d.realizadas
FROM (
    SELECT 'Nexa Digital' organizacao, 'mariana.costa@nexadigital.com.br' gerente,
           'Grupo Horizonte' cliente, 'Portal do Cliente' nome,
           'Portal web para atendimento e acompanhamento de solicitações.' descricao,
           '#4F46E5' cor, 62 progresso, 'Em andamento' status,
           '2026-01-15' inicio, '2027-02-28' fim, 720.00 horas, 410.00 realizadas
    UNION ALL SELECT 'Nexa Digital', 'felipe.almeida@nexadigital.com.br',
           'Clínica Vida Plena', 'Modernização do Atendimento',
           'Digitalização do fluxo de agendamento e atendimento.', '#0D9488',
           25, 'Em andamento', '2026-09-01', '2027-04-30', 540.00, 135.00
    UNION ALL SELECT 'Orbit Sistemas', 'rafael.mendes@orbitsistemas.com.br',
           'Rede Nova Estação', 'Plataforma de Vendas',
           'Implantação de plataforma integrada de vendas.', '#2563EB',
           100, 'Concluída', '2026-01-05', '2026-08-30', 680.00, 650.00
    UNION ALL SELECT 'Orbit Sistemas', 'lucas.ferreira@orbitsistemas.com.br',
           'Logística Express', 'Rastreamento de Entregas',
           'Sistema de rastreamento e gestão de entregas.', '#D97706',
           48, 'Em andamento', '2026-06-01', '2027-03-31', 900.00, 390.00
    UNION ALL SELECT 'InovaTech', 'camila.rocha@inovatech.com.br',
           'Educa Mais', 'Ambiente Virtual de Aprendizagem',
           'Desenvolvimento de ambiente virtual para alunos e docentes.', '#7C3AED',
           10, 'Em andamento', '2026-10-01', '2027-08-31', 1100.00, 110.00
    UNION ALL SELECT 'InovaTech', 'andre.carvalho@inovatech.com.br',
           'Solar Energia', 'Monitoramento de Usinas',
           'Painel de monitoramento de geração e desempenho energético.', '#16A34A',
           0, 'Planejada', '2027-01-10', '2027-09-30', 800.00, 0.00
    UNION ALL SELECT 'Ponto Ágil', 'eduardo.lima@pontoagil.com.br',
           'Construtora Vale Verde', 'Gestão de Obras',
           'Sistema de acompanhamento físico e financeiro de obras.', '#DB2777',
           78, 'Em andamento', '2026-02-01', '2027-01-31', 1000.00, 780.00
    UNION ALL SELECT 'Ponto Ágil', 'renata.oliveira@pontoagil.com.br',
           'Mercado Central', 'E-commerce e Estoque',
           'Implantação de loja virtual integrada ao controle de estoque.', '#0891B2',
           0, 'Bloqueada', '2026-07-01', '2027-05-31', 850.00, 95.00
) d
JOIN organizacao o ON o.nome_fantasia = d.organizacao
JOIN usuario u ON u.email = d.gerente
JOIN cliente c ON c.nome = d.cliente AND c.organizacao_id = o.id;

-- ------------------------------------------------------------
-- 5. PROJETO_USUARIO
-- Somente administradores e gerentes participam dos projetos.
-- ------------------------------------------------------------
INSERT INTO projeto_usuario (projeto_id, usuario_id, papel)
SELECT p.id, u.id,
       CASE WHEN u.papel = 'Administrador' THEN 'Admin' ELSE 'Colaborador' END
FROM projeto p
JOIN usuario u ON u.organizacao_id = p.organizacao_id
WHERE u.email IN (
    'mariana.costa@nexadigital.com.br', 'felipe.almeida@nexadigital.com.br',
    'beatriz.nogueira@nexadigital.com.br', 'rafael.mendes@orbitsistemas.com.br',
    'lucas.ferreira@orbitsistemas.com.br', 'patricia.gomes@orbitsistemas.com.br',
    'camila.rocha@inovatech.com.br', 'andre.carvalho@inovatech.com.br',
    'isabela.martins@inovatech.com.br', 'eduardo.lima@pontoagil.com.br',
    'renata.oliveira@pontoagil.com.br', 'thiago.ribeiro@pontoagil.com.br'
);

-- ------------------------------------------------------------
-- 6. SPRINTS
-- ------------------------------------------------------------
INSERT INTO sprint
(projeto_id, nome, objetivo, progresso, status, data_inicio, data_fim)
SELECT p.id, d.nome, d.objetivo, d.progresso, d.status, d.inicio, d.fim
FROM (
    SELECT 'Portal do Cliente' projeto, 'Sprint 01 - Fundação' nome,
           'Estruturar arquitetura, repositório e banco de dados.' objetivo,
           100 progresso, 'Finalizada' status, '2026-01-15' inicio, '2026-02-05' fim
    UNION ALL SELECT 'Portal do Cliente', 'Sprint 02 - Acesso',
           'Definir autenticação e gestão de perfis.', 100, 'Finalizada', '2026-02-06', '2026-02-26'
    UNION ALL SELECT 'Portal do Cliente', 'Sprint 03 - Solicitações',
           'Construir fluxo de abertura e acompanhamento.', 60, 'Em andamento', '2026-11-20', '2026-12-18'
    UNION ALL SELECT 'Modernização do Atendimento', 'Sprint 01 - Diagnóstico',
           'Mapear o processo atual e requisitos.', 100, 'Finalizada', '2026-09-01', '2026-09-20'
    UNION ALL SELECT 'Modernização do Atendimento', 'Sprint 02 - Agendamento',
           'Desenhar e implementar o fluxo de agendamento.', 25, 'Em andamento', '2026-11-01', '2026-12-20'
    UNION ALL SELECT 'Plataforma de Vendas', 'Sprint 01 - Catálogo',
           'Disponibilizar catálogo de produtos.', 100, 'Finalizada', '2026-01-05', '2026-02-10'
    UNION ALL SELECT 'Plataforma de Vendas', 'Sprint 02 - Pedidos',
           'Implementar o fluxo de pedidos.', 100, 'Finalizada', '2026-02-11', '2026-03-20'
    UNION ALL SELECT 'Rastreamento de Entregas', 'Sprint 01 - Integrações',
           'Mapear integrações com transportadoras.', 100, 'Finalizada', '2026-06-01', '2026-07-10'
    UNION ALL SELECT 'Rastreamento de Entregas', 'Sprint 02 - Rastreamento',
           'Construir consulta de status das entregas.', 45, 'Em andamento', '2026-11-15', '2026-12-20'
    UNION ALL SELECT 'Ambiente Virtual de Aprendizagem', 'Sprint 01 - Requisitos',
           'Consolidar requisitos acadêmicos e técnicos.', 30, 'Em andamento', '2026-11-01', '2026-12-20'
    UNION ALL SELECT 'Monitoramento de Usinas', 'Sprint 01 - Planejamento',
           'Definir escopo e arquitetura da solução.', 0, 'Planejada', '2027-01-10', '2027-01-30'
    UNION ALL SELECT 'Gestão de Obras', 'Sprint 01 - Painel gerencial',
           'Consolidar indicadores de avanço das obras.', 100, 'Finalizada', '2026-02-01', '2026-03-01'
    UNION ALL SELECT 'Gestão de Obras', 'Sprint 02 - Custos',
           'Implementar acompanhamento de custos.', 70, 'Em andamento', '2026-11-15', '2026-12-22'
    UNION ALL SELECT 'E-commerce e Estoque', 'Sprint 01 - Desbloqueio',
           'Resolver dependências e aprovar novo escopo.', 0, 'Planejada', '2027-01-05', '2027-01-25'
) d
JOIN projeto p ON p.nome = d.projeto;

-- ------------------------------------------------------------
-- 7. SPRINT_USUARIO
-- Gerentes e administradores, sem usuários desenvolvedores.
-- ------------------------------------------------------------
INSERT INTO sprint_usuario (sprint_id, usuario_id)
SELECT s.id, u.id
FROM sprint s
JOIN projeto p ON p.id = s.projeto_id
JOIN usuario u ON u.organizacao_id = p.organizacao_id
WHERE u.papel IN ('Administrador', 'Gerente')
  AND u.email IN (
    'mariana.costa@nexadigital.com.br', 'felipe.almeida@nexadigital.com.br',
    'beatriz.nogueira@nexadigital.com.br', 'rafael.mendes@orbitsistemas.com.br',
    'lucas.ferreira@orbitsistemas.com.br', 'patricia.gomes@orbitsistemas.com.br',
    'camila.rocha@inovatech.com.br', 'andre.carvalho@inovatech.com.br',
    'isabela.martins@inovatech.com.br', 'eduardo.lima@pontoagil.com.br',
    'renata.oliveira@pontoagil.com.br', 'thiago.ribeiro@pontoagil.com.br'
);

-- ------------------------------------------------------------
-- 8. TAREFAS
-- As tarefas são vinculadas a projetos/sprints e atribuídas
-- exclusivamente a Administradores ou Gerentes.
-- ------------------------------------------------------------
INSERT INTO tarefa
(projeto_id, sprint_id, status_id, prioridade_id, tarefa_pai_id,
 titulo, descricao, criado_por, atribuido_para, story_points,
 horas_estimadas, horas_realizadas, is_subtarefa, data_inicio, data_fim)
SELECT p.id, s.id, st.id, pr.id, NULL,
       d.titulo, d.descricao, criador.id, responsavel.id, d.story_points,
       d.horas_estimadas, d.horas_realizadas, FALSE, d.inicio, d.fim
FROM (
    SELECT 'Portal do Cliente' projeto, 'Sprint 01 - Fundação' sprint,
           'Concluída' status, 'Alta' prioridade, 'Definir arquitetura da solução' titulo,
           'Documentar arquitetura e principais componentes do portal.' descricao,
           'mariana.costa@nexadigital.com.br' criador,
           'felipe.almeida@nexadigital.com.br' responsavel,
           5 story_points, 16.00 horas_estimadas, 15.00 horas_realizadas,
           '2026-01-15' inicio, '2026-01-25' fim
    UNION ALL SELECT 'Portal do Cliente', 'Sprint 01 - Fundação', 'Concluída', 'Média',
           'Modelar banco de dados', 'Definir entidades, relacionamentos e regras de integridade.',
           'mariana.costa@nexadigital.com.br', 'beatriz.nogueira@nexadigital.com.br',
           8, 24.00, 26.00, '2026-01-18', '2026-02-02'
    UNION ALL SELECT 'Portal do Cliente', 'Sprint 02 - Acesso', 'Concluída', 'Alta',
           'Definir política de acesso', 'Estabelecer regras de autenticação e autorização.',
           'mariana.costa@nexadigital.com.br', 'felipe.almeida@nexadigital.com.br',
           5, 18.00, 20.00, '2026-02-06', '2026-02-20'
    UNION ALL SELECT 'Portal do Cliente', 'Sprint 03 - Solicitações', 'Em andamento', 'Alta',
           'Mapear fluxo de solicitações', 'Documentar etapas e regras do atendimento.',
           'felipe.almeida@nexadigital.com.br', 'beatriz.nogueira@nexadigital.com.br',
           5, 20.00, 12.00, '2026-11-20', '2026-12-12'
    UNION ALL SELECT 'Portal do Cliente', 'Sprint 03 - Solicitações', 'Bloqueada', 'Alta',
           'Validar integração com CRM', 'Aguardar credenciais e validação do sistema externo.',
           'felipe.almeida@nexadigital.com.br', 'felipe.almeida@nexadigital.com.br',
           8, 32.00, 8.00, '2026-11-22', '2026-12-08'
    UNION ALL SELECT 'Modernização do Atendimento', 'Sprint 01 - Diagnóstico', 'Concluída', 'Média',
           'Entrevistar áreas de atendimento', 'Consolidar necessidades das áreas envolvidas.',
           'felipe.almeida@nexadigital.com.br', 'felipe.almeida@nexadigital.com.br',
           3, 12.00, 10.00, '2026-09-01', '2026-09-12'
    UNION ALL SELECT 'Modernização do Atendimento', 'Sprint 02 - Agendamento', 'Em andamento', 'Alta',
           'Aprovar protótipo de agendamento', 'Validar protótipo com os responsáveis do cliente.',
           'felipe.almeida@nexadigital.com.br', 'beatriz.nogueira@nexadigital.com.br',
           5, 16.00, 5.00, '2026-11-01', '2026-12-15'
    UNION ALL SELECT 'Plataforma de Vendas', 'Sprint 01 - Catálogo', 'Concluída', 'Alta',
           'Aprovar estrutura do catálogo', 'Definir categorias e informações dos produtos.',
           'rafael.mendes@orbitsistemas.com.br', 'lucas.ferreira@orbitsistemas.com.br',
           5, 18.00, 18.00, '2026-01-05', '2026-01-25'
    UNION ALL SELECT 'Plataforma de Vendas', 'Sprint 02 - Pedidos', 'Concluída', 'Alta',
           'Validar jornada de compra', 'Validar regras do pedido até a confirmação.',
           'rafael.mendes@orbitsistemas.com.br', 'patricia.gomes@orbitsistemas.com.br',
           8, 30.00, 28.00, '2026-02-11', '2026-03-15'
    UNION ALL SELECT 'Rastreamento de Entregas', 'Sprint 01 - Integrações', 'Concluída', 'Média',
           'Levantar APIs das transportadoras', 'Catalogar endpoints e requisitos de integração.',
           'lucas.ferreira@orbitsistemas.com.br', 'lucas.ferreira@orbitsistemas.com.br',
           5, 20.00, 19.00, '2026-06-01', '2026-07-05'
    UNION ALL SELECT 'Rastreamento de Entregas', 'Sprint 02 - Rastreamento', 'Em andamento', 'Alta',
           'Definir indicadores de entrega', 'Definir métricas de prazo, ocorrências e localização.',
           'lucas.ferreira@orbitsistemas.com.br', 'patricia.gomes@orbitsistemas.com.br',
           5, 18.00, 9.00, '2026-11-15', '2026-12-18'
    UNION ALL SELECT 'Ambiente Virtual de Aprendizagem', 'Sprint 01 - Requisitos', 'Em andamento', 'Alta',
           'Aprovar requisitos acadêmicos', 'Validar requisitos com coordenação e secretaria.',
           'camila.rocha@inovatech.com.br', 'andre.carvalho@inovatech.com.br',
           8, 28.00, 8.00, '2026-11-01', '2026-12-19'
    UNION ALL SELECT 'Monitoramento de Usinas', 'Sprint 01 - Planejamento', 'Planejada', 'Média',
           'Definir escopo do monitoramento', 'Delimitar dados, indicadores e usuários da solução.',
           'camila.rocha@inovatech.com.br', 'isabela.martins@inovatech.com.br',
           5, 20.00, 0.00, '2027-01-10', '2027-01-25'
    UNION ALL SELECT 'Gestão de Obras', 'Sprint 01 - Painel gerencial', 'Concluída', 'Alta',
           'Definir indicadores da obra', 'Consolidar indicadores de prazo, custo e avanço.',
           'eduardo.lima@pontoagil.com.br', 'renata.oliveira@pontoagil.com.br',
           5, 20.00, 18.00, '2026-02-01', '2026-02-25'
    UNION ALL SELECT 'Gestão de Obras', 'Sprint 02 - Custos', 'Em andamento', 'Alta',
           'Revisar orçamento do projeto', 'Analisar orçamento previsto versus realizado.',
           'renata.oliveira@pontoagil.com.br', 'thiago.ribeiro@pontoagil.com.br',
           8, 30.00, 21.00, '2026-11-15', '2026-12-20'
    UNION ALL SELECT 'E-commerce e Estoque', 'Sprint 01 - Desbloqueio', 'Bloqueada', 'Alta',
           'Aprovar integração com ERP', 'Aguardando decisão do fornecedor sobre integração.',
           'eduardo.lima@pontoagil.com.br', 'renata.oliveira@pontoagil.com.br',
           8, 24.00, 4.00, '2026-07-01', '2026-12-01'
) d
JOIN projeto p ON p.nome = d.projeto
JOIN sprint s ON s.projeto_id = p.id AND s.nome = d.sprint
JOIN status_tarefa st ON st.nome = d.status
JOIN prioridade pr ON pr.nome = d.prioridade
JOIN usuario criador ON criador.email = d.criador
JOIN usuario responsavel ON responsavel.email = d.responsavel;

-- ------------------------------------------------------------
-- 9. TAREFA_USUARIO
-- Uma atribuição de responsável por tarefa, sempre gerente/admin.
-- ------------------------------------------------------------
INSERT INTO tarefa_usuario (tarefa_id, usuario_id, papel)
SELECT t.id, u.id, 'Responsável'
FROM tarefa t
JOIN usuario u ON u.id = t.atribuido_para
WHERE u.papel IN ('Administrador', 'Gerente')
  AND t.titulo IN (
    'Definir arquitetura da solução', 'Modelar banco de dados',
    'Definir política de acesso', 'Mapear fluxo de solicitações',
    'Validar integração com CRM', 'Entrevistar áreas de atendimento',
    'Aprovar protótipo de agendamento', 'Aprovar estrutura do catálogo',
    'Validar jornada de compra', 'Levantar APIs das transportadoras',
    'Definir indicadores de entrega', 'Aprovar requisitos acadêmicos',
    'Definir escopo do monitoramento', 'Definir indicadores da obra',
    'Revisar orçamento do projeto', 'Aprovar integração com ERP'
);

-- ------------------------------------------------------------
-- 12. TAREFA_TAG
-- Utiliza as tags já cadastradas no script principal.
-- ------------------------------------------------------------
INSERT INTO tarefa_tag (tarefa_id, tag_id)
SELECT t.id, tg.id
FROM (
    SELECT 'Definir arquitetura da solução' tarefa, 'Documentação' tag
    UNION ALL SELECT 'Modelar banco de dados', 'Banco de Dados'
    UNION ALL SELECT 'Definir política de acesso', 'Segurança'
    UNION ALL SELECT 'Mapear fluxo de solicitações', 'Documentação'
    UNION ALL SELECT 'Validar integração com CRM', 'API'
    UNION ALL SELECT 'Entrevistar áreas de atendimento', 'Documentação'
    UNION ALL SELECT 'Aprovar protótipo de agendamento', 'Frontend'
    UNION ALL SELECT 'Aprovar estrutura do catálogo', 'Documentação'
    UNION ALL SELECT 'Validar jornada de compra', 'Testes'
    UNION ALL SELECT 'Levantar APIs das transportadoras', 'API'
    UNION ALL SELECT 'Definir indicadores de entrega', 'Melhoria'
    UNION ALL SELECT 'Aprovar requisitos acadêmicos', 'Documentação'
    UNION ALL SELECT 'Definir escopo do monitoramento', 'Documentação'
    UNION ALL SELECT 'Definir indicadores da obra', 'Melhoria'
    UNION ALL SELECT 'Revisar orçamento do projeto', 'Urgente'
    UNION ALL SELECT 'Aprovar integração com ERP', 'API'
) d
JOIN tarefa t ON t.titulo = d.tarefa
JOIN tag tg ON tg.nome = d.tag
WHERE tg.nome <> 'Bloqueio';

-- ------------------------------------------------------------
-- 13. ATUALIZAÇÃO DE PROGRESSO DAS SPRINTS E PROJETOS
-- Considera tarefas não canceladas no denominador.
-- ------------------------------------------------------------
UPDATE sprint s
SET s.progresso = (
    SELECT COALESCE(
        ROUND(
            SUM(CASE WHEN st.nome = 'Concluída' THEN 1 ELSE 0 END) * 100.0 /
            NULLIF(SUM(CASE WHEN st.nome <> 'Cancelada' THEN 1 ELSE 0 END), 0),
            0
        ), 0
    )
    FROM tarefa t
    JOIN status_tarefa st ON st.id = t.status_id
    WHERE t.sprint_id = s.id
)
WHERE s.projeto_id IN (SELECT id FROM projeto);

UPDATE projeto p
SET p.progresso = (
    SELECT COALESCE(
        ROUND(
            SUM(CASE WHEN st.nome = 'Concluída' THEN 1 ELSE 0 END) * 100.0 /
            NULLIF(SUM(CASE WHEN st.nome <> 'Cancelada' THEN 1 ELSE 0 END), 0),
            0
        ), 0
    )
    FROM tarefa t
    JOIN status_tarefa st ON st.id = t.status_id
    WHERE t.projeto_id = p.id
);

COMMIT;

-- ------------------------------------------------------------
-- 14. CONSULTAS DE CONFERÊNCIA
-- ------------------------------------------------------------
SELECT o.nome_fantasia, u.nome, u.papel, p.nome AS perfil
FROM usuario u
JOIN organizacao o ON o.id = u.organizacao_id
JOIN perfil p ON p.id = u.perfil_id
WHERE u.email LIKE '%@nexadigital.com.br'
   OR u.email LIKE '%@orbitsistemas.com.br'
   OR u.email LIKE '%@inovatech.com.br'
   OR u.email LIKE '%@pontoagil.com.br'
ORDER BY o.nome_fantasia, u.nome;

SELECT p.nome AS projeto, p.status, p.progresso,
       COUNT(t.id) AS total_tarefas
FROM projeto p
LEFT JOIN tarefa t ON t.projeto_id = p.id
WHERE p.nome IN (
    'Portal do Cliente', 'Modernização do Atendimento',
    'Plataforma de Vendas', 'Rastreamento de Entregas',
    'Ambiente Virtual de Aprendizagem', 'Monitoramento de Usinas',
    'Gestão de Obras', 'E-commerce e Estoque'
)
GROUP BY p.id, p.nome, p.status, p.progresso
ORDER BY p.nome;

