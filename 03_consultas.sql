-- KV Agenda | Experiência Prática IV | PostgreSQL 17
-- 03 - Consultas exploratórias (SELECT).
-- Execute no banco kv_agenda_db após os scripts 01 e 02.
-- Estas consultas apenas leem os dados, sem alterar os registros.

-- Consulta 1: agenda de atendimentos confirmados ou pendentes.
-- JOINs recuperam os nomes do cliente, profissional, serviço e salão.
SELECT a.id_agendamento, a.data, a.hora_inicio, a.hora_fim,
       e.nome AS estabelecimento, c.nome AS cliente,
       p.nome AS profissional, s.nome AS servico, a.status
FROM public.agendamento AS a
INNER JOIN public.cliente AS c ON c.id_cliente = a.id_cliente
INNER JOIN public.profissional AS p ON p.id_profissional = a.id_profissional
INNER JOIN public.servico AS s ON s.id_servico = a.id_servico
INNER JOIN public.estabelecimento AS e ON e.id_estabelecimento = p.id_estabelecimento
WHERE a.status IN ('confirmado', 'pendente')
ORDER BY a.data, a.hora_inicio, a.id_agendamento
LIMIT 10;

-- Consulta 2: serviços por profissional no Espaço Bella Flor (ID 1).
-- A tabela associativa resolve o relacionamento muitos para muitos.
SELECT e.nome AS estabelecimento, p.nome AS profissional,
       s.nome AS servico, s.preco, s.duracao_min
FROM public.profissional_servico AS ps
INNER JOIN public.profissional AS p ON p.id_profissional = ps.id_profissional
INNER JOIN public.servico AS s ON s.id_servico = ps.id_servico
INNER JOIN public.estabelecimento AS e ON e.id_estabelecimento = p.id_estabelecimento
WHERE e.id_estabelecimento = 1
ORDER BY p.nome, s.preco DESC, s.id_servico
LIMIT 10;

-- Consulta 3: histórico de agendamentos da cliente Maria (ID 1).
-- O filtro pelo identificador evita confundir clientes com o mesmo nome.
SELECT c.nome AS cliente, a.data, a.hora_inicio,
       s.nome AS servico, p.nome AS profissional,
       a.valor_previsto, a.status
FROM public.cliente AS c
INNER JOIN public.agendamento AS a ON a.id_cliente = c.id_cliente
INNER JOIN public.servico AS s ON s.id_servico = a.id_servico
INNER JOIN public.profissional AS p ON p.id_profissional = a.id_profissional
WHERE c.id_cliente = 1
ORDER BY a.data DESC, a.hora_inicio DESC, a.id_agendamento DESC
LIMIT 10;

-- Consulta 4: valores efetivamente recebidos por estabelecimento em novembro de 2026.
-- SUM agrega os pagamentos realizados, inclusive parcelas de um atendimento.
SELECT e.nome AS estabelecimento, COUNT(pg.id_pagamento) AS pagamentos_recebidos,
       SUM(pg.valor) AS total_recebido
FROM public.pagamento AS pg
INNER JOIN public.agendamento AS a ON a.id_agendamento = pg.id_agendamento
INNER JOIN public.profissional AS p ON p.id_profissional = a.id_profissional
INNER JOIN public.estabelecimento AS e ON e.id_estabelecimento = p.id_estabelecimento
WHERE pg.situacao = 'pago'
  AND pg.data_pagamento >= '2026-11-01'
  AND pg.data_pagamento < '2026-12-01'
GROUP BY e.id_estabelecimento, e.nome
ORDER BY total_recebido DESC, e.id_estabelecimento
LIMIT 10;

-- Consulta 5: saldo a receber dos agendamentos não cancelados.
-- LEFT JOIN preserva atendimentos que ainda não têm pagamento efetuado.
-- COALESCE substitui o total nulo por zero; HAVING filtra saldos positivos.
SELECT a.id_agendamento, c.nome AS cliente, a.data, a.status,
       a.valor_previsto, COALESCE(SUM(pg.valor), 0) AS total_pago,
       a.valor_previsto - COALESCE(SUM(pg.valor), 0) AS saldo_a_receber
FROM public.agendamento AS a
INNER JOIN public.cliente AS c ON c.id_cliente = a.id_cliente
LEFT JOIN public.pagamento AS pg ON pg.id_agendamento = a.id_agendamento
                               AND pg.situacao = 'pago'
WHERE a.status <> 'cancelado'
GROUP BY a.id_agendamento, c.nome, a.data, a.status, a.valor_previsto
HAVING a.valor_previsto - COALESCE(SUM(pg.valor), 0) > 0
ORDER BY saldo_a_receber DESC, a.id_agendamento
LIMIT 10;
