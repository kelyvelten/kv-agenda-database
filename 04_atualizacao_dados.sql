-- KV Agenda | Experiência Prática IV | PostgreSQL 17
-- 04 - Atualizações condicionais (UPDATE).
-- Execute no banco kv_agenda_db após os scripts 01, 02 e 03.
-- Todos os dados utilizados são fictícios. Execute uma vez.

BEGIN;

-- Impede a execução em outro banco de dados.
DO $$
BEGIN
    IF current_database() <> 'kv_agenda_db' THEN
        RAISE EXCEPTION 'Conecte-se ao banco kv_agenda_db.';
    END IF;
END $$;

-- UPDATE 1: atualizar o telefone fictício da cliente Maria (ID 1).
-- O filtro pela chave primária e pelo valor anterior evita alterações indevidas.
UPDATE public.cliente
SET telefone = '00000000031'
WHERE id_cliente = 1
  AND id_estabelecimento = 1
  AND telefone = '00000000011';

-- UPDATE 2: reajustar o preço da coloração capilar do Espaço Bella Flor.
-- O preço atual do serviço muda; o valor previsto dos agendamentos é preservado.
UPDATE public.servico
SET preco = 165.00
WHERE id_servico = 3
  AND id_estabelecimento = 1
  AND preco = 150.00;

-- UPDATE 3: confirmar o agendamento de Juliana (ID 7).
-- A CTE recupera o registro alterado e grava o histórico na mesma operação.
-- Mariana (ID 2) representa a recepcionista fictícia do estabelecimento.
WITH alterado AS (
    UPDATE public.agendamento
    SET status = 'confirmado'
    WHERE id_agendamento = 7
      AND id_cliente = 2
      AND status = 'pendente'
    RETURNING id_agendamento, data, hora_inicio, status
)
INSERT INTO public.historico_agendamento
    (id_agendamento, id_usuario, data_hora_alteracao,
     status_anterior, status_novo, data_hora_anterior, data_hora_nova, motivo)
SELECT id_agendamento, 2, CURRENT_TIMESTAMP,
       'pendente', status, data + hora_inicio, data + hora_inicio,
       'Confirmação do atendimento pela recepção (demonstração).'
FROM alterado;

COMMIT;

-- Conferência: três linhas com os novos valores.
SELECT '1 - Telefone de Maria' AS verificacao,
       telefone::TEXT AS resultado
FROM public.cliente WHERE id_cliente = 1
UNION ALL
SELECT '2 - Preço da coloração', preco::TEXT
FROM public.servico WHERE id_servico = 3
UNION ALL
SELECT '3 - Status de Juliana', status::TEXT
FROM public.agendamento WHERE id_agendamento = 7
ORDER BY verificacao;
