-- ============================================================
-- BANCO DE DADOS - SISTEMA DE GERENCIAMENTO DE PROJETOS E TAREFAS
-- ============================================================

DROP DATABASE IF EXISTS sistema_gestao;

CREATE DATABASE sistema_gestao
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE sistema_gestao;


-- ============================================================
-- 1. ORGANIZAÇÃO
-- ============================================================

CREATE TABLE organizacao (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome_fantasia VARCHAR(150) NOT NULL,
    razao_social VARCHAR(200),
    cnpj VARCHAR(18) UNIQUE,
    contato VARCHAR(150),
    email VARCHAR(150),
    telefone VARCHAR(20),
    is_ativo BOOLEAN DEFAULT TRUE,
    data_desativacao DATETIME NULL,
    data_criacao DATETIME DEFAULT CURRENT_TIMESTAMP
);


-- ============================================================
-- 2. PERFIL
-- ============================================================

CREATE TABLE perfil (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(50) NOT NULL UNIQUE,
    descricao VARCHAR(255)
);


-- ============================================================
-- 3. USUÁRIO
-- ============================================================

CREATE TABLE usuario (
    id INT AUTO_INCREMENT PRIMARY KEY,

    organizacao_id INT NOT NULL,
    perfil_id INT NOT NULL,

    nome VARCHAR(150) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    cpf VARCHAR(14) UNIQUE,
    telefone VARCHAR(20),
    cargo VARCHAR(100),

    papel VARCHAR(50),

    -- Autenticação
    senha VARCHAR(255) NULL,
    auth_token VARCHAR(255) NULL,
    auth_token_expiry DATETIME NULL,

    -- Recuperação de senha
    reset_token VARCHAR(255) NULL,
    reset_token_expiry DATETIME NULL,

    -- Convite e primeiro acesso
    convite_token VARCHAR(64) NULL,
    convite_token_expiry DATETIME NULL,
    primeiro_acesso_validado BOOLEAN NOT NULL DEFAULT FALSE,

    -- Controle do usuário
    is_ativo BOOLEAN DEFAULT TRUE,
    data_desativacao DATETIME NULL,

    data_criacao DATETIME DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao DATETIME DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_usuario_organizacao
        FOREIGN KEY (organizacao_id)
        REFERENCES organizacao(id),

    CONSTRAINT fk_usuario_perfil
        FOREIGN KEY (perfil_id)
        REFERENCES perfil(id)
);

CREATE INDEX idx_usuario_auth_token
    ON usuario(auth_token);

CREATE INDEX idx_usuario_reset_token
    ON usuario(reset_token);


-- ============================================================
-- 4. CLIENTE
-- ============================================================

CREATE TABLE cliente (
    id INT AUTO_INCREMENT PRIMARY KEY,

    organizacao_id INT NOT NULL,

    nome VARCHAR(150) NOT NULL,
    documento VARCHAR(20),
    email VARCHAR(150),
    telefone VARCHAR(20),

    is_ativo BOOLEAN DEFAULT TRUE,
    data_desativacao DATETIME NULL,
    data_criacao DATETIME DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_cliente_organizacao
        FOREIGN KEY (organizacao_id)
        REFERENCES organizacao(id)
);


-- ============================================================
-- 5. PROJETO
-- ============================================================

CREATE TABLE projeto (
    id INT AUTO_INCREMENT PRIMARY KEY,

    organizacao_id INT NOT NULL,
    criado_por_id INT NULL,
    cliente_id INT NULL,
    aviso_prazo_enviado_para DATE NULL,

    nome VARCHAR(150) NOT NULL,
    descricao TEXT,
    cor VARCHAR(20) NULL,
    progresso INT NOT NULL DEFAULT 0,

    status ENUM(
        'Planejada',
        'Em andamento',
        'Concluída',
        'Bloqueada'
    ) DEFAULT 'Planejada',

    data_inicio DATE,
    data_fim DATE,

    horas_estimadas DECIMAL(10,2) DEFAULT 0.00,
    horas_realizadas DECIMAL(10,2) DEFAULT 0.00,
    data_criacao DATETIME DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao DATETIME DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_projeto_organizacao
        FOREIGN KEY (organizacao_id)
        REFERENCES organizacao(id),

    CONSTRAINT fk_projeto_cliente
        FOREIGN KEY (cliente_id)
        REFERENCES cliente(id)
);


-- ============================================================
-- 6. PROJETO_USUARIO
-- Relacionamento N:N entre projeto e usuário
-- ============================================================

CREATE TABLE projeto_usuario (
    projeto_id INT NOT NULL,
    usuario_id INT NOT NULL,

    papel ENUM(
        'Admin',
        'Colaborador'
    ) DEFAULT 'Colaborador',

    data_entrada DATETIME DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (projeto_id, usuario_id),

    CONSTRAINT fk_projeto_usuario_projeto
        FOREIGN KEY (projeto_id)
        REFERENCES projeto(id)
        ON DELETE CASCADE,

    CONSTRAINT fk_projeto_usuario_usuario
        FOREIGN KEY (usuario_id)
        REFERENCES usuario(id)
        ON DELETE CASCADE
);


-- ============================================================
-- 7. SPRINT
-- ============================================================

CREATE TABLE sprint (
    id INT AUTO_INCREMENT PRIMARY KEY,

    projeto_id INT NOT NULL,

    nome VARCHAR(150) NOT NULL,
    objetivo TEXT,
    progresso INT NOT NULL DEFAULT 0,

    status ENUM(
        'Planejada',
        'Em andamento',
        'Finalizada'
    ) DEFAULT 'Planejada',

    data_inicio DATE,
    data_fim DATE,

    data_criacao DATETIME DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_sprint_projeto
        FOREIGN KEY (projeto_id)
        REFERENCES projeto(id)
        ON DELETE CASCADE
);


-- ============================================================
-- 8. SPRINT_USUARIO
-- Relacionamento N:N entre sprint e usuário
-- ============================================================

CREATE TABLE sprint_usuario (
    sprint_id INT NOT NULL,
    usuario_id INT NOT NULL,

    data_entrada DATETIME DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (sprint_id, usuario_id),

    CONSTRAINT fk_sprint_usuario_sprint
        FOREIGN KEY (sprint_id)
        REFERENCES sprint(id)
        ON DELETE CASCADE,

    CONSTRAINT fk_sprint_usuario_usuario
        FOREIGN KEY (usuario_id)
        REFERENCES usuario(id)
        ON DELETE CASCADE
);


-- ============================================================
-- 9. STATUS DA TAREFA
-- ============================================================

CREATE TABLE status_tarefa (
    id INT AUTO_INCREMENT PRIMARY KEY,

    nome VARCHAR(50) NOT NULL UNIQUE,
    descricao VARCHAR(255)
);


INSERT INTO status_tarefa (id, nome, descricao) VALUES
(1, 'Planejada', 'Tarefa planejada, mas ainda não iniciada'),
(2, 'Em andamento', 'Tarefa atualmente em execução'),
(3, 'Concluída', 'Tarefa finalizada'),
(4, 'Bloqueada', 'Tarefa impedida de continuar'),
(5, 'Revisão', 'Tarefa aguardando revisão'),
(6, 'Cancelada', 'Tarefa cancelada');


-- ============================================================
-- 10. PRIORIDADE
-- ============================================================

CREATE TABLE prioridade (
    id INT AUTO_INCREMENT PRIMARY KEY,

    nome VARCHAR(50) NOT NULL UNIQUE,
    descricao VARCHAR(255)
);


INSERT INTO prioridade (id, nome, descricao) VALUES
(1, 'Baixa', 'Tarefa de baixa prioridade'),
(2, 'Média', 'Tarefa de prioridade média'),
(3, 'Alta', 'Tarefa de alta prioridade');


-- ============================================================
-- 11. TAREFA
-- ============================================================

CREATE TABLE tarefa (
    id INT AUTO_INCREMENT PRIMARY KEY,

    projeto_id INT NOT NULL,
    sprint_id INT NULL,

    status_id INT NOT NULL,
    prioridade_id INT NOT NULL,

    tarefa_pai_id INT NULL,

    titulo VARCHAR(200) NOT NULL,
    descricao TEXT,
    criado_por INT NULL,
    atribuido_para INT NULL,

    story_points INT NULL,

    horas_estimadas DECIMAL(10,2) DEFAULT 0.00,
    horas_realizadas DECIMAL(10,2) DEFAULT 0.00,

    is_subtarefa BOOLEAN DEFAULT FALSE,

    data_inicio DATE NULL,
    data_fim DATE NULL,

    data_criacao DATETIME DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao DATETIME DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_tarefa_projeto
        FOREIGN KEY (projeto_id)
        REFERENCES projeto(id)
        ON DELETE CASCADE,

    CONSTRAINT fk_tarefa_sprint
        FOREIGN KEY (sprint_id)
        REFERENCES sprint(id)
        ON DELETE SET NULL,

    CONSTRAINT fk_tarefa_status
        FOREIGN KEY (status_id)
        REFERENCES status_tarefa(id),

    CONSTRAINT fk_tarefa_prioridade
        FOREIGN KEY (prioridade_id)
        REFERENCES prioridade(id),

    CONSTRAINT fk_tarefa_pai
        FOREIGN KEY (tarefa_pai_id)
        REFERENCES tarefa(id)
        ON DELETE SET NULL,

    CONSTRAINT fk_tarefa_criado_por
        FOREIGN KEY (criado_por)
        REFERENCES usuario(id),

    CONSTRAINT fk_tarefa_atribuido_para
        FOREIGN KEY (atribuido_para)
        REFERENCES usuario(id)
);


-- ============================================================
-- 12. TAREFA_USUARIO
-- Relacionamento N:N entre tarefa e usuário
-- ============================================================

CREATE TABLE tarefa_usuario (
    tarefa_id INT NOT NULL,
    usuario_id INT NOT NULL,

    papel ENUM(
        'Responsável',
        'Colaborador'
    ) DEFAULT 'Colaborador',

    data_atribuicao DATETIME DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (tarefa_id, usuario_id),

    CONSTRAINT fk_tarefa_usuario_tarefa
        FOREIGN KEY (tarefa_id)
        REFERENCES tarefa(id)
        ON DELETE CASCADE,

    CONSTRAINT fk_tarefa_usuario_usuario
        FOREIGN KEY (usuario_id)
        REFERENCES usuario(id)
        ON DELETE CASCADE
);


-- ============================================================
-- 13. TAG
-- ============================================================

CREATE TABLE tag (
    id INT AUTO_INCREMENT PRIMARY KEY,

    nome VARCHAR(50) NOT NULL UNIQUE,
    descricao VARCHAR(255),

    data_criacao DATETIME DEFAULT CURRENT_TIMESTAMP
);


-- ============================================================
-- 14. TAREFA_TAG
-- Relacionamento N:N entre tarefa e tag
-- ============================================================

CREATE TABLE tarefa_tag (
    tarefa_id INT NOT NULL,
    tag_id INT NOT NULL,

    PRIMARY KEY (tarefa_id, tag_id),

    CONSTRAINT fk_tarefa_tag_tarefa
        FOREIGN KEY (tarefa_id)
        REFERENCES tarefa(id)
        ON DELETE CASCADE,

    CONSTRAINT fk_tarefa_tag_tag
        FOREIGN KEY (tag_id)
        REFERENCES tag(id)
        ON DELETE CASCADE
);


-- ============================================================
-- 15. PROJETO_MARCO
-- ============================================================

CREATE TABLE projeto_marco (
    id INT AUTO_INCREMENT PRIMARY KEY,

    projeto_id INT NOT NULL,

    nome VARCHAR(150) NOT NULL,
    data DATE NOT NULL,
    concluido TINYINT(1) NOT NULL DEFAULT 0,

    data_criacao DATETIME DEFAULT CURRENT_TIMESTAMP,

    INDEX idx_projeto_marco_projeto (projeto_id),

    CONSTRAINT fk_projeto_marco_projeto
        FOREIGN KEY (projeto_id)
        REFERENCES projeto(id)
        ON DELETE CASCADE
);


-- ============================================================
-- 16. PROJETO_RISCO
-- ============================================================

CREATE TABLE projeto_risco (
    id INT AUTO_INCREMENT PRIMARY KEY,

    projeto_id INT NOT NULL,

    descricao VARCHAR(500) NOT NULL,

    data_criacao DATETIME DEFAULT CURRENT_TIMESTAMP,

    INDEX idx_projeto_risco_projeto (projeto_id),

    CONSTRAINT fk_projeto_risco_projeto
        FOREIGN KEY (projeto_id)
        REFERENCES projeto(id)
        ON DELETE CASCADE
);


-- ============================================================
-- DADOS INICIAIS
-- ============================================================


-- ============================================================
-- ORGANIZAÇÕES
-- ============================================================

INSERT INTO organizacao
(nome_fantasia, razao_social, cnpj, contato, email, telefone)
VALUES
(
    'Avantt Tecnologia',
    'Avantt Tecnologia LTDA',
    '11.111.111/0001-11',
    'Bruno Milici',
    'contato@avantt.com',
    '(11) 99999-1111'
),
(
    'TOTVS',
    'TOTVS S.A.',
    '53.113.791/0001-22',
    'Mariana Alves',
    'mariana.alves@totvs.com.br',
    '(11) 99999-2222'
),
(
    'Locaweb',
    'LWSA S/A',
    '02.351.877/0001-52',
    'Rafael Moreira',
    'rafael.moreira@locaweb.com.br',
    '(11) 99999-3333'
),
(
    'Stefanini',
    'Stefanini Consultoria e Assessoria em Informática S.A.',
    '58.069.360/0001-20',
    'Juliana Pereira',
    'juliana.pereira@stefanini.com',
    '(19) 99999-4444'
),
(
    'Magazine Luiza',
    'Magazine Luiza S/A',
    '47.960.950/0001-21',
    'Felipe Nogueira',
    'felipe.nogueira@magazineluiza.com.br',
    '(16) 99999-5555'
),
(
    'Luizalabs',
    'Luizalabs Computação e Sistemas de Informação LTDA',
    '07.623.088/0001-47',
    'Camila Ferreira',
    'camila.ferreira@luizalabs.com',
    '(34) 99999-6666'
);


-- ============================================================
-- PERFIS
-- ============================================================

INSERT INTO perfil
(nome, descricao)
VALUES
('Administrador', 'Administrador da organização'),
('Gerente', 'Gerente de projetos'),
('Desenvolvedor', 'Membro da equipe de desenvolvimento'),
('Colaborador', 'Colaborador da organização');


-- ============================================================
-- USUÁRIOS
-- ============================================================

INSERT INTO usuario
(
    organizacao_id,
    perfil_id,
    nome,
    email,
    cpf,
    telefone,
    cargo,
    papel,
    senha
)
VALUES
-- Avantt Tecnologia (organizacao_id = 1)
(
    1,
    1,
    'Bruno Milici',
    'bruno@avantt.com',
    '111.111.111-11',
    '(11) 99999-1111',
    'Administrador',
    'Administrador',
    'Avantt@Adm2026'
),
(
    1,
    2,
    'Carlos Oliveira',
    'carlos@avantt.com',
    '222.222.222-22',
    '(11) 99999-2222',
    'Gerente de Projetos',
    'Gerente',
    'Avantt@Carlos'
),
(
    1,
    3,
    'Ana Souza',
    'ana@avantt.com',
    '333.333.333-33',
    '(11) 99999-3333',
    'Desenvolvedora',
    'Desenvolvedor',
    'Ana@dev2026'
),
(
    1,
    3,
    'João Santos',
    'joao@avantt.com',
    '444.444.444-44',
    '(11) 99999-4444',
    'Desenvolvedor',
    'Desenvolvedor',
    'j@dev2026'
),

-- TOTVS (organizacao_id = 2)
(
    2,
    1,
    'Mariana Alves',
    'mariana.alves@totvs.com.br',
    '555.555.555-55',
    '(11) 99999-2222',
    'Administradora',
    'Administrador',
    'Totvs@Adm2026'
),
(
    2,
    3,
    'Lucas Ribeiro',
    'lucas.ribeiro@totvs.com.br',
    '666.666.666-66',
    '(11) 98888-2001',
    'Desenvolvedor',
    'Desenvolvedor',
    'Lucas@dev2026'
),

-- Locaweb (organizacao_id = 3)
(
    3,
    2,
    'Rafael Moreira',
    'rafael.moreira@locaweb.com.br',
    '777.777.777-77',
    '(11) 99999-3333',
    'Gerente de Projetos',
    'Gerente',
    'Locaweb@Adm2026'
),
(
    3,
    3,
    'Patrícia Gomes',
    'patricia.gomes@locaweb.com.br',
    '888.888.888-88',
    '(11) 98888-3001',
    'Desenvolvedora',
    'Desenvolvedor',
    'pati@dev2026'
),

-- Stefanini (organizacao_id = 4)
(
    4,
    1,
    'Juliana Pereira',
    'juliana.pereira@stefanini.com',
    '999.999.999-99',
    '(19) 99999-4444',
    'Administradora',
    'Administrador',
    'Stefanini@Adm2026'
),
(
    4,
    3,
    'Thiago Barbosa',
    'thiago.barbosa@stefanini.com',
    '101.010.101-01',
    '(19) 98888-4001',
    'Desenvolvedor',
    'Desenvolvedor',
    'thiago@dev2026'
),

-- Magazine Luiza (organizacao_id = 5)
(
    5,
    2,
    'Felipe Nogueira',
    'felipe.nogueira@magazineluiza.com.br',
    '121.212.121-21',
    '(16) 99999-5555',
    'Gerente de Projetos',
    'Gerente',
    'MagazineL@Adm2026'
),
(
    5,
    4,
    'Larissa Teixeira',
    'larissa.teixeira@magazineluiza.com.br',
    '131.313.131-31',
    '(16) 98888-5001',
    'Analista',
    'Colaborador',
    'Lari@colab2026'
),

-- Luizalabs (organizacao_id = 6)
(
    6,
    1,
    'Camila Ferreira',
    'camila.ferreira@luizalabs.com',
    '141.414.141-41',
    '(34) 99999-6666',
    'Administradora',
    'Administrador',
    'Luizalabs@Adm2026'
),
(
    6,
    3,
    'Gustavo Rocha',
    'gustavo.rocha@luizalabs.com',
    '151.515.151-51',
    '(34) 98888-6001',
    'Desenvolvedor',
    'Desenvolvedor',
    'gustavo@dev2026'
);


-- ============================================================
-- CLIENTES
-- ============================================================

INSERT INTO cliente
(
    organizacao_id,
    nome,
    documento,
    email,
    telefone
)
VALUES
-- Avantt Tecnologia (organizacao_id = 1)
(1, 'Empresa Alpha', '12.345.678/0001-01', 'contato@alpha.com', '(11) 98888-1111'),
(1, 'Empresa Beta', '23.456.789/0001-02', 'contato@beta.com', '(11) 98888-2222'),

-- TOTVS (organizacao_id = 2)
(2, 'Indústria Metalúrgica Horizonte', '56.789.012/0001-05', 'contato@metalurgicahorizonte.com.br', '(11) 98888-5555'),
(2, 'Supermercados Bom Preço', '67.890.123/0001-06', 'contato@supbompreco.com.br', '(11) 98888-6666'),

-- Locaweb (organizacao_id = 3)
(3, 'Casa & Conforto Loja Virtual', '78.901.234/0001-07', 'contato@casaconforto.com.br', '(11) 98888-7777'),
(3, 'Agência Pixel Criativa', '89.012.345/0001-08', 'contato@pixelcriativa.com.br', '(11) 98888-8888'),

-- Stefanini (organizacao_id = 4)
(4, 'Banco Meridional', '90.123.456/0001-09', 'contato@bancomeridional.com.br', '(19) 98888-9999'),
(4, 'Logística TransBrasil', '01.234.567/0001-10', 'contato@transbrasil.com.br', '(19) 98888-1010'),

-- Magazine Luiza (organizacao_id = 5)
(5, 'Distribuidora Santa Clara', '13.579.246/0001-11', 'contato@santaclara.com.br', '(16) 98888-1111'),
(5, 'Eletro Vale Comércio', '24.680.135/0001-12', 'contato@eletrovale.com.br', '(16) 98888-1212'),

-- Luizalabs (organizacao_id = 6)
(6, 'PagFácil Pagamentos', '35.791.357/0001-13', 'contato@pagfacil.com.br', '(34) 98888-1313'),
(6, 'Rede Educacional Saber', '46.802.468/0001-14', 'contato@redesaber.com.br', '(34) 98888-1414');


-- ============================================================
-- PROJETOS
-- ============================================================

INSERT INTO projeto
(
    organizacao_id,
    cliente_id,
    nome,
    descricao,
    status,
    data_inicio,
    data_fim,
    horas_estimadas
)
VALUES
-- Avantt Tecnologia (organizacao_id = 1)
(1, 1, 'Sistema de Gestão', 'Desenvolvimento de sistema para gerenciamento de projetos e tarefas.', 'Em andamento', '2026-01-10', '2026-12-20', 1200.00),
(1, 2, 'Dashboard Gerencial', 'Desenvolvimento de dashboard para acompanhamento de indicadores.', 'Planejada', '2026-04-01', '2026-08-30', 600.00),

-- TOTVS (organizacao_id = 2)
(2, 3, 'Integração ERP', 'Integração do ERP da indústria com os módulos de estoque e produção.', 'Em andamento', '2026-02-15', '2026-09-30', 1100.00),
(2, 4, 'Painel de Vendas', 'Painel de acompanhamento de vendas e margem por loja.', 'Planejada', '2026-06-01', '2026-11-15', 500.00),

-- Locaweb (organizacao_id = 3)
(3, 5, 'Migração para Nuvem', 'Migração da loja virtual para infraestrutura em nuvem com alta disponibilidade.', 'Em andamento', '2026-03-01', '2026-08-31', 800.00),
(3, 6, 'Site Institucional', 'Criação do novo site institucional com blog e formulário de contato.', 'Planejada', '2026-05-10', '2026-09-20', 350.00),

-- Stefanini (organizacao_id = 4)
(4, 7, 'Modernização do Internet Banking', 'Reestruturação do internet banking com foco em segurança e usabilidade.', 'Em andamento', '2026-01-20', '2026-12-10', 1500.00),
(4, 8, 'Rastreamento de Frota', 'Sistema de rastreamento de entregas em tempo real.', 'Planejada', '2026-07-01', '2026-12-15', 950.00),

-- Magazine Luiza (organizacao_id = 5)
(5, 9, 'Portal de Pedidos B2B', 'Portal para pedidos de revendedores com controle de crédito.', 'Em andamento', '2026-02-10', '2026-10-15', 1000.00),
(5, 10, 'Controle de Estoque', 'Sistema de controle de estoque integrado ao ponto de venda.', 'Planejada', '2026-06-15', '2026-11-30', 650.00),

-- Luizalabs (organizacao_id = 6)
(6, 11, 'Plataforma de Pagamentos', 'Desenvolvimento da API e do painel de gestão de pagamentos.', 'Em andamento', '2026-03-10', '2026-11-20', 1300.00),
(6, 12, 'Ambiente Virtual de Aprendizagem', 'Plataforma de ensino a distância com trilhas e avaliações.', 'Planejada', '2026-08-01', '2026-12-18', 850.00);


-- ============================================================
-- PROJETO_USUARIO
-- ============================================================

INSERT INTO projeto_usuario
(
    projeto_id,
    usuario_id,
    papel
)
VALUES
-- Avantt Tecnologia
(1, 1, 'Admin'),
(1, 2, 'Admin'),
(1, 3, 'Colaborador'),
(1, 4, 'Colaborador'),

(2, 1, 'Admin'),
(2, 3, 'Colaborador'),

-- TOTVS
(3, 5, 'Admin'),        -- Mariana Alves
(3, 6, 'Colaborador'),  -- Lucas Ribeiro

(4, 5, 'Admin'),
(4, 6, 'Colaborador'),

-- Locaweb
(5, 7, 'Admin'),        -- Rafael Moreira
(5, 8, 'Colaborador'),  -- Patrícia Gomes

(6, 7, 'Admin'),
(6, 8, 'Colaborador'),

-- Stefanini
(7, 9, 'Admin'),        -- Juliana Pereira
(7, 10, 'Colaborador'), -- Thiago Barbosa

(8, 9, 'Admin'),
(8, 10, 'Colaborador'),

-- Magazine Luiza
(9, 11, 'Admin'),       -- Felipe Nogueira
(9, 12, 'Colaborador'), -- Larissa Teixeira

(10, 11, 'Admin'),
(10, 12, 'Colaborador'),

-- Luizalabs
(11, 13, 'Admin'),      -- Camila Ferreira
(11, 14, 'Colaborador'),-- Gustavo Rocha

(12, 13, 'Admin'),
(12, 14, 'Colaborador');


-- ============================================================
-- SPRINTS
-- ============================================================

INSERT INTO sprint
(
    projeto_id,
    nome,
    objetivo,
    status,
    data_inicio,
    data_fim
)
VALUES
-- Projeto 1: Sistema de Gestão (Avantt)
(1, 'Sprint 01', 'Configuração inicial do sistema.', 'Finalizada', '2026-01-10', '2026-01-24'),
(1, 'Sprint 02', 'Desenvolvimento do módulo de usuários.', 'Finalizada', '2026-01-25', '2026-02-08'),
(1, 'Sprint 03', 'Desenvolvimento do módulo de projetos.', 'Em andamento', '2026-02-09', '2026-02-23'),
(1, 'Sprint 04', 'Desenvolvimento do módulo de tarefas.', 'Planejada', '2026-02-24', '2026-03-10'),

-- Projeto 2: Dashboard Gerencial (Avantt)
(2, 'Sprint Dashboard 01', 'Levantamento dos indicadores.', 'Planejada', '2026-04-01', '2026-04-15'),
(2, 'Sprint Dashboard 02', 'Desenvolvimento dos dashboards.', 'Planejada', '2026-04-16', '2026-04-30'),

-- Projeto 3: Integração ERP (TOTVS)
(3, 'Sprint ERP 01', 'Mapeamento dos processos e modelagem da integração.', 'Finalizada', '2026-02-15', '2026-03-01'),
(3, 'Sprint ERP 02', 'Desenvolvimento dos conectores de estoque e produção.', 'Em andamento', '2026-03-02', '2026-03-16'),

-- Projeto 4: Painel de Vendas (TOTVS)
(4, 'Sprint Vendas 01', 'Levantamento dos indicadores de vendas.', 'Planejada', '2026-06-01', '2026-06-15'),
(4, 'Sprint Vendas 02', 'Desenvolvimento dos painéis por loja.', 'Planejada', '2026-06-16', '2026-06-30'),

-- Projeto 5: Migração para Nuvem (Locaweb)
(5, 'Sprint Nuvem 01', 'Planejamento da arquitetura em nuvem.', 'Finalizada', '2026-03-01', '2026-03-15'),
(5, 'Sprint Nuvem 02', 'Migração dos ambientes e testes de carga.', 'Em andamento', '2026-03-16', '2026-03-30'),

-- Projeto 6: Site Institucional (Locaweb)
(6, 'Sprint Site 01', 'Definição do layout e da estrutura do site.', 'Planejada', '2026-05-10', '2026-05-24'),
(6, 'Sprint Site 02', 'Desenvolvimento das páginas, blog e formulário.', 'Planejada', '2026-05-25', '2026-06-08'),

-- Projeto 7: Modernização do Internet Banking (Stefanini)
(7, 'Sprint Banking 01', 'Análise de segurança e levantamento de requisitos.', 'Finalizada', '2026-01-20', '2026-02-03'),
(7, 'Sprint Banking 02', 'Desenvolvimento do novo fluxo de autenticação.', 'Em andamento', '2026-02-04', '2026-02-18'),

-- Projeto 8: Rastreamento de Frota (Stefanini)
(8, 'Sprint Frota 01', 'Levantamento de requisitos e definição da arquitetura.', 'Planejada', '2026-07-01', '2026-07-15'),
(8, 'Sprint Frota 02', 'Desenvolvimento do módulo de rastreamento em tempo real.', 'Planejada', '2026-07-16', '2026-07-30'),

-- Projeto 9: Portal de Pedidos B2B (Magazine Luiza)
(9, 'Sprint B2B 01', 'Estrutura inicial do portal e cadastro de revendedores.', 'Finalizada', '2026-02-10', '2026-02-24'),
(9, 'Sprint B2B 02', 'Desenvolvimento do fluxo de pedidos e controle de crédito.', 'Em andamento', '2026-02-25', '2026-03-11'),

-- Projeto 10: Controle de Estoque (Magazine Luiza)
(10, 'Sprint Estoque 01', 'Levantamento de requisitos do estoque.', 'Planejada', '2026-06-15', '2026-06-29'),
(10, 'Sprint Estoque 02', 'Integração com o ponto de venda.', 'Planejada', '2026-06-30', '2026-07-14'),

-- Projeto 11: Plataforma de Pagamentos (Luizalabs)
(11, 'Sprint Pagamentos 01', 'Estrutura da API e modelagem das transações.', 'Finalizada', '2026-03-10', '2026-03-24'),
(11, 'Sprint Pagamentos 02', 'Desenvolvimento do painel de gestão de pagamentos.', 'Em andamento', '2026-03-25', '2026-04-08'),

-- Projeto 12: Ambiente Virtual de Aprendizagem (Luizalabs)
(12, 'Sprint AVA 01', 'Levantamento de requisitos e protótipo das telas.', 'Planejada', '2026-08-01', '2026-08-15'),
(12, 'Sprint AVA 02', 'Desenvolvimento das trilhas e avaliações.', 'Planejada', '2026-08-16', '2026-08-30');


-- ============================================================
-- TAGS
-- ============================================================

INSERT INTO tag
(nome, descricao)
VALUES
('Backend', 'Atividades relacionadas ao backend'),
('Frontend', 'Atividades relacionadas ao frontend'),
('Banco de Dados', 'Atividades relacionadas ao banco de dados'),
('Bug', 'Correção de problemas'),
('Melhoria', 'Melhoria ou otimização'),
('Documentação', 'Atividades de documentação'),
('Urgente', 'Atividade de alta urgência'),
('API', 'Atividades relacionadas a APIs'),
('Segurança', 'Atividades relacionadas à segurança'),
('Testes', 'Atividades de testes'),
('DevOps', 'Atividades de integração contínua, entrega contínua e automação de infraestrutura'),
('Infraestrutura', 'Atividades relacionadas a servidores, redes e ambientes'),
('Integração', 'Integração entre sistemas, serviços e módulos'),
('Refatoração', 'Reorganização do código sem alterar o comportamento'),
('Performance', 'Otimização de desempenho e tempo de resposta'),
('UX/UI', 'Atividades de design de interface e experiência do usuário'),
('Mobile', 'Atividades relacionadas a aplicativos mobile'),
('Deploy', 'Publicação e implantação de versões em ambientes'),
('Code Review', 'Revisão de código e validação de boas práticas'),
('Pesquisa', 'Estudos, provas de conceito e levantamento técnico'),
('Requisitos', 'Levantamento e análise de requisitos'),
('Relatórios', 'Atividades relacionadas a relatórios e dashboards'),
('Autenticação', 'Atividades de login, permissões e controle de acesso'),
('Cloud', 'Atividades relacionadas a serviços e migração para nuvem'),
('Automação', 'Automação de processos e rotinas'),
('Suporte', 'Atendimento e resolução de chamados'),
('Dívida Técnica', 'Pendências técnicas acumuladas que precisam ser tratadas'),
('Bloqueado', 'Atividade impedida por dependência ou pendência externa');


-- ============================================================
-- TAREFAS
-- ============================================================
INSERT INTO tarefa
(
    projeto_id,
    sprint_id,
    status_id,
    prioridade_id,
    tarefa_pai_id,
    titulo,
    descricao,
    story_points,
    horas_estimadas,
    is_subtarefa,
    data_inicio,
    data_fim
)
VALUES

-- ============ Projeto 1: Sistema de Gestão (Avantt) — tarefas 1 a 10 ============
(1, 1, 3, 3, NULL, 'Configurar banco de dados', 'Criar a estrutura inicial do banco de dados do sistema.', 5, 10.00, FALSE, '2026-01-10', '2026-01-15'),
(1, 1, 3, 2, NULL, 'Configurar ambiente backend', 'Configurar o ambiente inicial da aplicação backend.', 3, 8.00, FALSE, '2026-01-11', '2026-01-16'),
(1, 2, 3, 2, NULL, 'Criar cadastro de usuários', 'Implementar cadastro e gerenciamento de usuários.', 8, 20.00, FALSE, '2026-01-25', '2026-02-05'),
(1, 2, 2, 3, NULL, 'Implementar autenticação', 'Implementar login e autenticação dos usuários.', 8, 24.00, FALSE, '2026-01-28', '2026-02-08'),
(1, 3, 2, 2, NULL, 'Criar módulo de projetos', 'Desenvolver funcionalidades para gerenciamento de projetos.', 8, 24.00, FALSE, '2026-02-09', '2026-02-23'),
(1, 3, 1, 2, 5, 'Criar CRUD de projetos', 'Implementar operações de criação, consulta, atualização e exclusão.', 5, 16.00, TRUE, '2026-02-10', '2026-02-20'),
(1, 3, 1, 2, 5, 'Criar tela de projetos', 'Desenvolver a interface de gerenciamento de projetos.', 5, 16.00, TRUE, '2026-02-11', '2026-02-23'),
(1, 4, 1, 3, NULL, 'Criar módulo de tarefas', 'Implementar o gerenciamento de tarefas.', 13, 40.00, FALSE, '2026-02-24', '2026-03-10'),
(1, 4, 4, 3, 8, 'Implementar associação de usuários', 'Criar associação entre tarefas e usuários.', 5, 12.00, TRUE, '2026-02-25', '2026-03-05'),
(1, 4, 1, 2, 8, 'Implementar sistema de tags', 'Criar sistema de classificação das tarefas por tags.', 3, 8.00, TRUE, '2026-03-02', '2026-03-10'),

-- ============ Projeto 2: Dashboard Gerencial (Avantt) — tarefas 11 e 12 ============
(2, 5, 1, 2, NULL, 'Definir indicadores', 'Definir os indicadores que serão apresentados no dashboard.', 5, 12.00, FALSE, '2026-04-01', '2026-04-10'),
(2, 6, 1, 2, NULL, 'Desenvolver dashboard', 'Desenvolver os painéis gerenciais.', 8, 30.00, FALSE, '2026-04-16', '2026-04-30'),

-- ============ Projeto 3: Integração ERP (TOTVS) — tarefas 13 a 18 ============
(3, 7, 3, 3, NULL, 'Mapear processos de estoque e produção', 'Levantar e documentar os processos do ERP que serão integrados.', 5, 12.00, FALSE, '2026-02-15', '2026-02-22'),
(3, 7, 3, 2, NULL, 'Modelar contrato de integração', 'Definir os contratos de dados e os endpoints da integração.', 5, 14.00, FALSE, '2026-02-18', '2026-03-01'),
(3, 8, 2, 3, NULL, 'Desenvolver conector de estoque', 'Implementar o conector de sincronização do estoque com o ERP.', 8, 24.00, FALSE, '2026-03-02', '2026-03-16'),
(3, 8, 2, 3, 15, 'Implementar leitura de saldo de estoque', 'Consumir o saldo de estoque exposto pelo ERP.', 3, 8.00, TRUE, '2026-03-03', '2026-03-10'),
(3, 8, 1, 2, 15, 'Implementar envio de movimentações', 'Enviar as movimentações de estoque para o ERP.', 5, 12.00, TRUE, '2026-03-09', '2026-03-16'),
(3, 8, 1, 2, NULL, 'Desenvolver conector de produção', 'Implementar o conector das ordens de produção.', 8, 22.00, FALSE, '2026-03-04', '2026-03-16'),

-- ============ Projeto 4: Painel de Vendas (TOTVS) — tarefas 19 a 22 ============
(4, 9, 1, 2, NULL, 'Levantar indicadores de vendas', 'Definir com o cliente os indicadores de vendas e margem por loja.', 5, 12.00, FALSE, '2026-06-01', '2026-06-08'),
(4, 9, 1, 2, NULL, 'Mapear fontes de dados', 'Identificar as fontes de dados de vendas de cada loja.', 3, 8.00, FALSE, '2026-06-02', '2026-06-12'),
(4, 10, 1, 3, NULL, 'Desenvolver painel por loja', 'Criar o painel de vendas por loja com filtros por período.', 8, 28.00, FALSE, '2026-06-16', '2026-06-30'),
(4, 10, 1, 2, NULL, 'Criar exportação de relatórios', 'Permitir exportar os dados do painel em planilha.', 3, 10.00, FALSE, '2026-06-17', '2026-06-26'),

-- ============ Projeto 5: Migração para Nuvem (Locaweb) — tarefas 23 a 28 ============
(5, 11, 3, 3, NULL, 'Definir arquitetura em nuvem', 'Definir a arquitetura de nuvem com alta disponibilidade.', 5, 14.00, FALSE, '2026-03-01', '2026-03-08'),
(5, 11, 3, 2, NULL, 'Provisionar ambientes', 'Provisionar os ambientes de homologação e produção.', 5, 16.00, FALSE, '2026-03-05', '2026-03-15'),
(5, 12, 2, 3, NULL, 'Migrar banco de dados da loja', 'Migrar o banco de dados da loja virtual para a nuvem.', 8, 24.00, FALSE, '2026-03-16', '2026-03-30'),
(5, 12, 2, 3, 25, 'Executar migração de teste', 'Executar a migração completa em homologação e validar a integridade dos dados.', 5, 12.00, TRUE, '2026-03-17', '2026-03-24'),
(5, 12, 1, 2, 25, 'Configurar backup automático', 'Configurar a rotina de backup e restauração.', 3, 8.00, TRUE, '2026-03-20', '2026-03-27'),
(5, 12, 1, 2, NULL, 'Executar testes de carga', 'Executar testes de carga no novo ambiente.', 5, 14.00, FALSE, '2026-03-23', '2026-03-30'),

-- ============ Projeto 6: Site Institucional (Locaweb) — tarefas 29 a 32 ============
(6, 13, 1, 2, NULL, 'Definir layout do site', 'Criar o layout das páginas do site institucional.', 5, 16.00, FALSE, '2026-05-10', '2026-05-24'),
(6, 13, 1, 2, NULL, 'Definir estrutura de conteúdo', 'Organizar a estrutura de páginas e menus.', 3, 8.00, FALSE, '2026-05-11', '2026-05-17'),
(6, 14, 1, 2, NULL, 'Desenvolver páginas institucionais', 'Implementar as páginas do site.', 8, 24.00, FALSE, '2026-05-25', '2026-06-08'),
(6, 14, 1, 2, NULL, 'Criar blog e formulário de contato', 'Implementar o blog e o formulário de contato com envio de e-mail.', 5, 14.00, FALSE, '2026-05-26', '2026-06-05'),

-- ============ Projeto 7: Internet Banking (Stefanini) — tarefas 33 a 38 ============
(7, 15, 3, 3, NULL, 'Análise de segurança', 'Analisar as vulnerabilidades do internet banking atual.', 8, 20.00, FALSE, '2026-01-20', '2026-01-29'),
(7, 15, 3, 3, NULL, 'Levantar requisitos de usabilidade', 'Levantar requisitos de usabilidade com o cliente.', 5, 12.00, FALSE, '2026-01-22', '2026-02-03'),
(7, 16, 2, 3, NULL, 'Implementar novo fluxo de autenticação', 'Implementar o novo login com autenticação em duas etapas.', 13, 36.00, FALSE, '2026-02-04', '2026-02-18'),
(7, 16, 2, 3, 35, 'Implementar autenticação em dois fatores', 'Implementar o envio e a validação do código de verificação.', 5, 14.00, TRUE, '2026-02-05', '2026-02-12'),
(7, 16, 1, 2, 35, 'Criar tela de login', 'Desenvolver a nova interface de login.', 3, 8.00, TRUE, '2026-02-08', '2026-02-14'),
(7, 16, 1, 2, NULL, 'Implementar bloqueio por tentativas', 'Bloquear o acesso após tentativas de login inválidas.', 3, 8.00, FALSE, '2026-02-09', '2026-02-18'),

-- ============ Projeto 8: Rastreamento de Frota (Stefanini) — tarefas 39 a 42 ============
(8, 17, 1, 2, NULL, 'Levantar requisitos de rastreamento', 'Levantar os requisitos de rastreamento e dos relatórios de entrega.', 5, 12.00, FALSE, '2026-07-01', '2026-07-10'),
(8, 17, 1, 3, NULL, 'Definir arquitetura do sistema', 'Definir a arquitetura para receber dados de localização em tempo real.', 5, 14.00, FALSE, '2026-07-06', '2026-07-15'),
(8, 18, 1, 3, NULL, 'Desenvolver módulo de rastreamento', 'Implementar o recebimento e a exibição da localização em tempo real.', 13, 40.00, FALSE, '2026-07-16', '2026-07-30'),
(8, 18, 1, 2, NULL, 'Criar mapa de entregas', 'Exibir as entregas em um mapa com o status atualizado.', 8, 22.00, FALSE, '2026-07-20', '2026-07-28'),

-- ============ Projeto 9: Portal de Pedidos B2B (Magazine Luiza) — tarefas 43 a 48 ============
(9, 19, 3, 2, NULL, 'Criar estrutura inicial do portal', 'Configurar a estrutura inicial do portal de pedidos.', 5, 14.00, FALSE, '2026-02-10', '2026-02-18'),
(9, 19, 3, 2, NULL, 'Criar cadastro de revendedores', 'Implementar o cadastro e a aprovação de revendedores.', 8, 20.00, FALSE, '2026-02-12', '2026-02-24'),
(9, 20, 2, 3, NULL, 'Desenvolver fluxo de pedidos', 'Implementar a criação e o acompanhamento de pedidos.', 8, 24.00, FALSE, '2026-02-25', '2026-03-11'),
(9, 20, 2, 3, 45, 'Criar carrinho de pedidos', 'Implementar o carrinho com cálculo de valores.', 5, 12.00, TRUE, '2026-02-26', '2026-03-04'),
(9, 20, 1, 2, 45, 'Criar tela de acompanhamento', 'Mostrar o status dos pedidos ao revendedor.', 3, 8.00, TRUE, '2026-03-02', '2026-03-08'),
(9, 20, 1, 3, NULL, 'Implementar controle de crédito', 'Validar o limite de crédito do revendedor antes de confirmar o pedido.', 8, 20.00, FALSE, '2026-03-03', '2026-03-11'),

-- ============ Projeto 10: Controle de Estoque (Magazine Luiza) — tarefas 49 a 52 ============
(10, 21, 1, 2, NULL, 'Levantar requisitos de estoque', 'Levantar as regras de controle de estoque com o cliente.', 5, 12.00, FALSE, '2026-06-15', '2026-06-22'),
(10, 21, 1, 2, NULL, 'Modelar banco de dados do estoque', 'Modelar as tabelas de produtos, movimentações e inventário.', 5, 12.00, FALSE, '2026-06-18', '2026-06-29'),
(10, 22, 1, 3, NULL, 'Integrar com o ponto de venda', 'Atualizar o estoque automaticamente a cada venda.', 13, 36.00, FALSE, '2026-06-30', '2026-07-14'),
(10, 22, 1, 2, NULL, 'Criar alertas de estoque mínimo', 'Gerar alertas quando o estoque ficar abaixo do mínimo.', 3, 8.00, FALSE, '2026-07-01', '2026-07-10'),

-- ============ Projeto 11: Plataforma de Pagamentos (Luizalabs) — tarefas 53 a 58 ============
(11, 23, 3, 3, NULL, 'Definir modelo de transações', 'Modelar as entidades e os estados de uma transação de pagamento.', 5, 14.00, FALSE, '2026-03-10', '2026-03-17'),
(11, 23, 3, 3, NULL, 'Criar estrutura da API', 'Criar a estrutura inicial da API de pagamentos.', 8, 20.00, FALSE, '2026-03-12', '2026-03-24'),
(11, 24, 2, 3, NULL, 'Desenvolver painel de gestão', 'Implementar o painel de acompanhamento dos pagamentos.', 8, 24.00, FALSE, '2026-03-25', '2026-04-08'),
(11, 24, 2, 3, 55, 'Criar listagem de transações', 'Listar as transações com filtros por status e período.', 5, 12.00, TRUE, '2026-03-26', '2026-04-02'),
(11, 24, 1, 2, 55, 'Criar tela de detalhes da transação', 'Exibir os detalhes e o histórico de cada transação.', 3, 8.00, TRUE, '2026-03-30', '2026-04-06'),
(11, 24, 1, 3, NULL, 'Implementar estorno de pagamentos', 'Implementar a solicitação e o registro de estornos.', 8, 20.00, FALSE, '2026-04-01', '2026-04-08'),

-- ============ Projeto 12: Ambiente Virtual de Aprendizagem (Luizalabs) — tarefas 59 a 62 ============
(12, 25, 1, 2, NULL, 'Levantar requisitos do ambiente de aprendizagem', 'Levantar os requisitos de trilhas, turmas e avaliações.', 5, 12.00, FALSE, '2026-08-01', '2026-08-08'),
(12, 25, 1, 2, NULL, 'Prototipar telas principais', 'Criar o protótipo das telas de aluno e professor.', 5, 14.00, FALSE, '2026-08-05', '2026-08-15'),
(12, 26, 1, 2, NULL, 'Desenvolver trilhas de aprendizagem', 'Implementar a criação e a navegação das trilhas.', 8, 24.00, FALSE, '2026-08-16', '2026-08-28'),
(12, 26, 1, 3, NULL, 'Desenvolver módulo de avaliações', 'Implementar a criação e a correção de avaliações.', 8, 24.00, FALSE, '2026-08-17', '2026-08-30');


-- ============================================================
-- TAREFA_USUARIO
-- ============================================================

INSERT INTO tarefa_usuario
(
    tarefa_id,
    usuario_id,
    papel
)
VALUES
-- Projeto 1: Sistema de Gestão (Avantt)
(1, 3, 'Responsável'),
(1, 4, 'Colaborador'),

(2, 4, 'Responsável'),

(3, 3, 'Responsável'),
(3, 4, 'Colaborador'),

(4, 3, 'Responsável'),

(5, 2, 'Responsável'),
(5, 3, 'Colaborador'),

(6, 3, 'Responsável'),

(7, 4, 'Responsável'),

(8, 2, 'Responsável'),
(8, 3, 'Colaborador'),
(8, 4, 'Colaborador'),

(9, 4, 'Responsável'),

(10, 3, 'Responsável'),

-- Projeto 2: Dashboard Gerencial (Avantt)
(11, 3, 'Responsável'),

(12, 3, 'Responsável'),

-- Projeto 3: Integração ERP (TOTVS)
(13, 5, 'Responsável'),
(13, 6, 'Colaborador'),

(14, 6, 'Responsável'),

(15, 6, 'Responsável'),
(15, 5, 'Colaborador'),

(16, 6, 'Responsável'),

(17, 6, 'Responsável'),

(18, 6, 'Responsável'),

-- Projeto 4: Painel de Vendas (TOTVS)
(19, 5, 'Responsável'),
(19, 6, 'Colaborador'),

(20, 6, 'Responsável'),

(21, 6, 'Responsável'),
(21, 5, 'Colaborador'),

(22, 6, 'Responsável'),

-- Projeto 5: Migração para Nuvem (Locaweb)
(23, 7, 'Responsável'),
(23, 8, 'Colaborador'),

(24, 8, 'Responsável'),

(25, 8, 'Responsável'),
(25, 7, 'Colaborador'),

(26, 8, 'Responsável'),

(27, 8, 'Responsável'),

(28, 8, 'Responsável'),

-- Projeto 6: Site Institucional (Locaweb)
(29, 7, 'Responsável'),
(29, 8, 'Colaborador'),

(30, 7, 'Responsável'),

(31, 8, 'Responsável'),
(31, 7, 'Colaborador'),

(32, 8, 'Responsável'),

-- Projeto 7: Internet Banking (Stefanini)
(33, 9, 'Responsável'),
(33, 10, 'Colaborador'),

(34, 9, 'Responsável'),

(35, 10, 'Responsável'),
(35, 9, 'Colaborador'),

(36, 10, 'Responsável'),

(37, 10, 'Responsável'),

(38, 10, 'Responsável'),

-- Projeto 8: Rastreamento de Frota (Stefanini)
(39, 9, 'Responsável'),

(40, 9, 'Responsável'),
(40, 10, 'Colaborador'),

(41, 10, 'Responsável'),
(41, 9, 'Colaborador'),

(42, 10, 'Responsável'),

-- Projeto 9: Portal de Pedidos B2B (Magazine Luiza)
(43, 11, 'Responsável'),
(43, 12, 'Colaborador'),

(44, 12, 'Responsável'),

(45, 12, 'Responsável'),
(45, 11, 'Colaborador'),

(46, 12, 'Responsável'),

(47, 12, 'Responsável'),

(48, 11, 'Responsável'),
(48, 12, 'Colaborador'),

-- Projeto 10: Controle de Estoque (Magazine Luiza)
(49, 11, 'Responsável'),

(50, 12, 'Responsável'),

(51, 12, 'Responsável'),
(51, 11, 'Colaborador'),

(52, 12, 'Responsável'),

-- Projeto 11: Plataforma de Pagamentos (Luizalabs)
(53, 13, 'Responsável'),
(53, 14, 'Colaborador'),

(54, 14, 'Responsável'),

(55, 14, 'Responsável'),
(55, 13, 'Colaborador'),

(56, 14, 'Responsável'),

(57, 14, 'Responsável'),

(58, 14, 'Responsável'),
(58, 13, 'Colaborador'),

-- Projeto 12: Ambiente Virtual de Aprendizagem (Luizalabs)
(59, 13, 'Responsável'),

(60, 14, 'Responsável'),
(60, 13, 'Colaborador'),

(61, 14, 'Responsável'),

(62, 14, 'Responsável'),
(62, 13, 'Colaborador');


-- ============================================================
-- TAREFA_TAG
-- ============================================================

INSERT INTO tarefa_tag (tarefa_id, tag_id)
SELECT v.tarefa_id, t.id
FROM (
    -- Projeto 1: Sistema de Gestão (Avantt)
    SELECT 1 AS tarefa_id, 'Banco de Dados' AS tag_nome
    UNION ALL SELECT 1, 'Documentação'
    UNION ALL SELECT 2, 'Backend'
    UNION ALL SELECT 3, 'Backend'
    UNION ALL SELECT 3, 'API'
    UNION ALL SELECT 4, 'Backend'
    UNION ALL SELECT 4, 'Segurança'
    UNION ALL SELECT 5, 'Backend'
    UNION ALL SELECT 6, 'Backend'
    UNION ALL SELECT 6, 'API'
    UNION ALL SELECT 7, 'Frontend'
    UNION ALL SELECT 8, 'Backend'
    UNION ALL SELECT 9, 'Backend'
    UNION ALL SELECT 10, 'Frontend'

    -- Projeto 2: Dashboard Gerencial (Avantt)
    UNION ALL SELECT 11, 'Documentação'
    UNION ALL SELECT 12, 'Frontend'

    -- Projeto 3: Integração ERP (TOTVS)
    UNION ALL SELECT 13, 'Requisitos'
    UNION ALL SELECT 13, 'Documentação'
    UNION ALL SELECT 14, 'Integração'
    UNION ALL SELECT 14, 'API'
    UNION ALL SELECT 15, 'Integração'
    UNION ALL SELECT 15, 'Backend'
    UNION ALL SELECT 16, 'Backend'
    UNION ALL SELECT 16, 'Integração'
    UNION ALL SELECT 17, 'Backend'
    UNION ALL SELECT 17, 'Integração'
    UNION ALL SELECT 18, 'Backend'
    UNION ALL SELECT 18, 'Integração'

    -- Projeto 4: Painel de Vendas (TOTVS)
    UNION ALL SELECT 19, 'Requisitos'
    UNION ALL SELECT 19, 'Relatórios'
    UNION ALL SELECT 20, 'Banco de Dados'
    UNION ALL SELECT 20, 'Pesquisa'
    UNION ALL SELECT 21, 'Frontend'
    UNION ALL SELECT 21, 'Relatórios'
    UNION ALL SELECT 22, 'Backend'
    UNION ALL SELECT 22, 'Relatórios'

    -- Projeto 5: Migração para Nuvem (Locaweb)
    UNION ALL SELECT 23, 'Cloud'
    UNION ALL SELECT 23, 'Infraestrutura'
    UNION ALL SELECT 24, 'Infraestrutura'
    UNION ALL SELECT 24, 'DevOps'
    UNION ALL SELECT 25, 'Banco de Dados'
    UNION ALL SELECT 25, 'Cloud'
    UNION ALL SELECT 26, 'Testes'
    UNION ALL SELECT 26, 'Banco de Dados'
    UNION ALL SELECT 27, 'Automação'
    UNION ALL SELECT 27, 'DevOps'
    UNION ALL SELECT 28, 'Testes'
    UNION ALL SELECT 28, 'Performance'

    -- Projeto 6: Site Institucional (Locaweb)
    UNION ALL SELECT 29, 'UX/UI'
    UNION ALL SELECT 29, 'Frontend'
    UNION ALL SELECT 30, 'Requisitos'
    UNION ALL SELECT 30, 'UX/UI'
    UNION ALL SELECT 31, 'Frontend'
    UNION ALL SELECT 32, 'Frontend'
    UNION ALL SELECT 32, 'Backend'

    -- Projeto 7: Internet Banking (Stefanini)
    UNION ALL SELECT 33, 'Segurança'
    UNION ALL SELECT 33, 'Pesquisa'
    UNION ALL SELECT 34, 'Requisitos'
    UNION ALL SELECT 34, 'UX/UI'
    UNION ALL SELECT 35, 'Autenticação'
    UNION ALL SELECT 35, 'Backend'
    UNION ALL SELECT 35, 'Segurança'
    UNION ALL SELECT 36, 'Autenticação'
    UNION ALL SELECT 36, 'Segurança'
    UNION ALL SELECT 37, 'Frontend'
    UNION ALL SELECT 37, 'UX/UI'
    UNION ALL SELECT 38, 'Segurança'
    UNION ALL SELECT 38, 'Backend'

    -- Projeto 8: Rastreamento de Frota (Stefanini)
    UNION ALL SELECT 39, 'Requisitos'
    UNION ALL SELECT 40, 'Pesquisa'
    UNION ALL SELECT 40, 'Backend'
    UNION ALL SELECT 41, 'Backend'
    UNION ALL SELECT 41, 'API'
    UNION ALL SELECT 42, 'Frontend'
    UNION ALL SELECT 42, 'UX/UI'

    -- Projeto 9: Portal de Pedidos B2B (Magazine Luiza)
    UNION ALL SELECT 43, 'Backend'
    UNION ALL SELECT 43, 'Frontend'
    UNION ALL SELECT 44, 'Backend'
    UNION ALL SELECT 44, 'Banco de Dados'
    UNION ALL SELECT 45, 'Backend'
    UNION ALL SELECT 45, 'API'
    UNION ALL SELECT 46, 'Frontend'
    UNION ALL SELECT 46, 'Backend'
    UNION ALL SELECT 47, 'Frontend'
    UNION ALL SELECT 47, 'UX/UI'
    UNION ALL SELECT 48, 'Backend'
    UNION ALL SELECT 48, 'API'

    -- Projeto 10: Controle de Estoque (Magazine Luiza)
    UNION ALL SELECT 49, 'Requisitos'
    UNION ALL SELECT 50, 'Banco de Dados'
    UNION ALL SELECT 51, 'Integração'
    UNION ALL SELECT 51, 'Backend'
    UNION ALL SELECT 52, 'Backend'
    UNION ALL SELECT 52, 'Automação'

    -- Projeto 11: Plataforma de Pagamentos (Luizalabs)
    UNION ALL SELECT 53, 'Banco de Dados'
    UNION ALL SELECT 53, 'Backend'
    UNION ALL SELECT 54, 'API'
    UNION ALL SELECT 54, 'Backend'
    UNION ALL SELECT 55, 'Frontend'
    UNION ALL SELECT 55, 'Relatórios'
    UNION ALL SELECT 56, 'Frontend'
    UNION ALL SELECT 56, 'Relatórios'
    UNION ALL SELECT 57, 'Frontend'
    UNION ALL SELECT 57, 'UX/UI'
    UNION ALL SELECT 58, 'Backend'
    UNION ALL SELECT 58, 'API'

    -- Projeto 12: Ambiente Virtual de Aprendizagem (Luizalabs)
    UNION ALL SELECT 59, 'Requisitos'
    UNION ALL SELECT 60, 'UX/UI'
    UNION ALL SELECT 60, 'Frontend'
    UNION ALL SELECT 61, 'Backend'
    UNION ALL SELECT 61, 'Frontend'
    UNION ALL SELECT 62, 'Backend'
    UNION ALL SELECT 62, 'Frontend'
) AS v
JOIN tag t ON t.nome = v.tag_nome;


-- ============================================================
-- VIEWS DE MÉTRICAS
-- ============================================================

-- Distribuição de tarefas por status (gráfico de pizza)
CREATE OR REPLACE VIEW vw_status_distribution AS
SELECT
    t.projeto_id,
    s.nome AS status,
    COUNT(*) AS quantidade
FROM tarefa t
JOIN status_tarefa s ON t.status_id = s.id
GROUP BY t.projeto_id, s.nome;

-- Taxa de conclusão de tarefas por projeto
CREATE OR REPLACE VIEW vw_completion_rate AS
SELECT
    t.projeto_id,
    SUM(CASE WHEN s.nome = 'Concluída' THEN 1 ELSE 0 END) AS concluidas,
    COUNT(*) AS total,
    ROUND(
        100.0 * SUM(CASE WHEN s.nome = 'Concluída' THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0),
        2
    ) AS pct_conclusao
FROM tarefa t
JOIN status_tarefa s ON t.status_id = s.id
GROUP BY t.projeto_id;

-- Número de tarefas atrasadas por projeto
CREATE OR REPLACE VIEW vw_overdue_tasks AS
SELECT
    t.projeto_id,
    COUNT(*) AS tarefas_atrasadas
FROM tarefa t
JOIN status_tarefa s ON t.status_id = s.id
WHERE t.data_fim IS NOT NULL
  AND t.data_fim < CURDATE()
  AND s.nome <> 'Concluída'
GROUP BY t.projeto_id;

-- Lista das tarefas atrasadas
CREATE OR REPLACE VIEW vw_top_overdue_tasks AS
SELECT
    t.id AS tarefa_id,
    t.projeto_id,
    t.sprint_id,
    t.titulo,
    t.data_fim,
    s.nome AS status,
    DATEDIFF(CURDATE(), t.data_fim) AS dias_atraso
FROM tarefa t
JOIN status_tarefa s ON t.status_id = s.id
WHERE t.data_fim IS NOT NULL
  AND t.data_fim < CURDATE()
  AND s.nome <> 'Concluída';

-- Tarefas por pessoa
CREATE OR REPLACE VIEW vw_tasks_by_member AS
SELECT
    u.id AS usuario_id,
    u.nome AS usuario_nome,
    t.projeto_id,
    COUNT(*) AS tarefas,
    COALESCE(SUM(t.horas_estimadas), 0) AS horas_estimadas
FROM tarefa_usuario tu
JOIN usuario u ON tu.usuario_id = u.id
JOIN tarefa t ON tu.tarefa_id = t.id
GROUP BY u.id, u.nome, t.projeto_id;

-- Horas estimadas por projeto
CREATE OR REPLACE VIEW vw_hours_estimated_by_project AS
SELECT
    projeto_id,
    COALESCE(SUM(horas_estimadas), 0) AS horas_estimadas_total
FROM tarefa
GROUP BY projeto_id;


-- ============================================================
-- PROGRESSO DE SPRINTS E PROJETOS
-- ============================================================

UPDATE sprint s
SET s.progresso = (
    SELECT COALESCE(
        ROUND(
            SUM(CASE WHEN st.nome = 'Concluída' THEN 1 ELSE 0 END) * 100.0 /
            NULLIF(SUM(CASE WHEN st.nome <> 'Cancelada' THEN 1 ELSE 0 END), 0)
        ),
        0
    )
    FROM tarefa t
    JOIN status_tarefa st ON st.id = t.status_id
    WHERE t.sprint_id = s.id
)
WHERE s.id > 0;

UPDATE projeto p
SET p.progresso = (
    SELECT COALESCE(
        ROUND(
            SUM(CASE WHEN st.nome = 'Concluída' THEN 1 ELSE 0 END) * 100.0 /
            NULLIF(SUM(CASE WHEN st.nome <> 'Cancelada' THEN 1 ELSE 0 END), 0)
        ),
        0
    )
    FROM tarefa t
    JOIN status_tarefa st ON st.id = t.status_id
    WHERE t.projeto_id = p.id
)
WHERE p.id > 0;


-- ============================================================
-- FIM DO SCRIPT
-- ============================================================