-- KPIs disponíveis no resumo Gold de projetos e tarefas.

-- Tarefas e horas estimadas por projeto.
SELECT
    project,
    project_status,
    total_tarefas,
    total_horas_estimadas
FROM tarefas.tasks_gold
ORDER BY total_horas_estimadas DESC;

-- Percentual de tarefas atrasadas por projeto.
SELECT
    project,
    total_tarefas,
    tarefas_atrasadas,
    ROUND(100.0 * tarefas_atrasadas / NULLIF(total_tarefas, 0), 1) AS percentual_atrasado
FROM tarefas.tasks_gold
ORDER BY tarefas_atrasadas DESC;

-- Quantidade de projetos por status.
SELECT
    project_status,
    COUNT(*) AS quantidade_projetos,
    SUM(total_tarefas) AS quantidade_tarefas
FROM tarefas.tasks_gold
GROUP BY project_status
ORDER BY quantidade_projetos DESC;
