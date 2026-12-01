-- KV Agenda | Experiência Prática IV | PostgreSQL 17
-- 05 - Exclusões condicionais (DELETE).
-- Execute no banco kv_agenda_db após os scripts 01 a 04.
-- Dados fictícios; execute uma vez. Não exclui agendamentos,
-- pagamentos nem registros de histórico.

BEGIN;

-- Proteção contra execução no banco incorreto.
DO $$
BEGIN
    IF current_database() <> 'kv_agenda_db' THEN
        RAISE EXCEPTION 'Conecte-se ao banco kv_agenda_db.';
    END IF;
END $$;

-- DELETE 1: remover Sofia (ID 6), cliente sem conta ou agendamento.
-- NOT EXISTS impede a exclusão caso existam agendamentos vinculados.
DELETE FROM public.cliente AS c
WHERE c.id_cliente = 6
  AND c.id_estabelecimento = 2
  AND c.nome = 'Sofia'
  AND c.id_usuario IS NULL
  AND NOT EXISTS (
      SELECT 1 FROM public.agendamento AS a
      WHERE a.id_cliente = c.id_cliente
  )
RETURNING id_cliente, nome;

-- DELETE 2: remover o vínculo de Isabela (ID 4) com design de
-- sobrancelhas (ID 5), supondo que deixou de oferecer esse serviço.
-- O par completo da chave primária identifica apenas um vínculo.
-- O filtro protege inclusive agendamentos históricos ou cancelados.
DELETE FROM public.profissional_servico AS ps
WHERE ps.id_profissional = 4
  AND ps.id_servico = 5
  AND NOT EXISTS (
      SELECT 1 FROM public.agendamento AS a
      WHERE a.id_profissional = ps.id_profissional
        AND a.id_servico = ps.id_servico
  )
RETURNING id_profissional, id_servico;

-- DELETE 3: remover um bloqueio de agenda de demonstração encerrado,
-- em 30/11/2026, das 09h às 12h, sem atendimentos sobrepostos.
-- A tabela não é referenciada por outras tabelas no modelo atual.
DELETE FROM public.disponibilidade AS d
WHERE d.id_disponibilidade = 10
  AND d.id_profissional = 4
  AND d.data = DATE '2026-11-30'
  AND d.hora_inicio = TIME '09:00'
  AND d.hora_fim = TIME '12:00'
  AND d.disponivel = FALSE
  AND NOT EXISTS (
      SELECT 1 FROM public.agendamento AS a
      WHERE a.id_profissional = d.id_profissional
        AND a.data = d.data
        AND a.hora_inicio < d.hora_fim
        AND a.hora_fim > d.hora_inicio
  )
RETURNING id_disponibilidade, id_profissional, data;

COMMIT;

-- Conferência final: zero indica ausência do registro selecionado.
-- Se algum resultado for maior que zero, verifique as dependências.
SELECT '1 - Cliente Sofia' AS verificacao, COUNT(*) AS registros_restantes
FROM public.cliente WHERE id_cliente = 6
UNION ALL
SELECT '2 - Vínculo Isabela / sobrancelhas', COUNT(*)
FROM public.profissional_servico WHERE id_profissional = 4 AND id_servico = 5
UNION ALL
SELECT '3 - Bloqueio de disponibilidade', COUNT(*)
FROM public.disponibilidade WHERE id_disponibilidade = 10
ORDER BY verificacao;
