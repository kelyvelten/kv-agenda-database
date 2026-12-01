-- KV Agenda | Experiência Prática IV | PostgreSQL 17
-- 02 - Povoamento das 13 tabelas com dados exclusivamente fictícios.
-- Execute uma única vez, no banco kv_agenda_db, após o script 01.
BEGIN;
SET LOCAL search_path TO public;

-- Proteção contra execução no banco errado ou sobre dados existentes.
DO $$
DECLARE t TEXT; ocupado BOOLEAN;
BEGIN
    IF current_database() <> 'kv_agenda_db' THEN
        RAISE EXCEPTION 'Conecte-se ao banco kv_agenda_db.';
    END IF;
    FOREACH t IN ARRAY ARRAY['cep_localidade','estabelecimento','usuario',
        'cliente','profissional','servico','profissional_servico',
        'disponibilidade','agendamento','pagamento','historico_agendamento',
        'horario_funcionamento','profissional_especialidade']
    LOOP
        EXECUTE format('SELECT EXISTS (SELECT 1 FROM public.%I)', t) INTO ocupado;
        IF ocupado THEN
            RAISE EXCEPTION 'A tabela % já contém dados. Carga inicial cancelada.', t;
        END IF;
    END LOOP;
END $$;

-- 1. Localidades: dados ilustrativos de endereço.
INSERT INTO cep_localidade (cep, cidade, estado) VALUES
('29255000', 'Marechal Floriano', 'ES'),
('29260000', 'Domingos Martins', 'ES');

-- 2. Estabelecimentos: dependem das localidades.
INSERT INTO estabelecimento
(id_estabelecimento, nome, cnpj, logradouro, numero, complemento, bairro, cep, telefone) VALUES
(1, 'Espaço Bella Flor', NULL, 'Rua Exemplo A', '100', NULL, 'Centro', '29255000', '00000000001'),
(2, 'Studio Essência', NULL, 'Rua Exemplo B', '200', 'Sala 2', 'Centro', '29260000', '00000000002');

-- 3. Usuários: contas de demonstração inativas, sem credenciais reais.
INSERT INTO usuario (id_usuario, id_estabelecimento, nome, email, senha_hash, perfil, ativo) VALUES
(1, 1, 'Carolina', 'carolina@example.invalid', 'DEMO_SEM_LOGIN', 'gestor', FALSE),
(2, 1, 'Mariana', 'mariana@example.invalid', 'DEMO_SEM_LOGIN', 'recepcionista', FALSE),
(3, 1, 'Ana', 'ana@example.invalid', 'DEMO_SEM_LOGIN', 'profissional', FALSE),
(4, 2, 'Patricia', 'patricia@example.invalid', 'DEMO_SEM_LOGIN', 'gestor', FALSE),
(5, 2, 'Beatriz', 'beatriz@example.invalid', 'DEMO_SEM_LOGIN', 'profissional', FALSE),
(6, 1, 'Maria', 'maria@example.invalid', 'DEMO_SEM_LOGIN', 'cliente', FALSE);

-- 4. Clientes: conta de acesso opcional (NULL quando não cadastrada).
INSERT INTO cliente (id_cliente, id_estabelecimento, id_usuario, nome, telefone, email) VALUES
(1, 1, 6, 'Maria', '00000000011', 'maria@example.invalid'),
(2, 1, NULL, 'Juliana', '00000000012', 'juliana@example.invalid'),
(3, 1, NULL, 'Fernanda', '00000000013', 'fernanda@example.invalid'),
(4, 2, NULL, 'Camila', '00000000014', 'camila@example.invalid'),
(5, 2, NULL, 'Renata', '00000000015', 'renata@example.invalid'),
(6, 2, NULL, 'Sofia', '00000000016', 'sofia@example.invalid');

-- 5. Profissionais: vinculados ao respectivo estabelecimento.
INSERT INTO profissional (id_profissional, id_estabelecimento, id_usuario, nome, telefone) VALUES
(1, 1, 3, 'Ana', '00000000021'),
(2, 1, NULL, 'Lucas', '00000000022'),
(3, 2, 5, 'Beatriz', '00000000023'),
(4, 2, NULL, 'Isabela', '00000000024');

-- 6. Serviços: preços e durações positivos, associados aos salões.
INSERT INTO servico (id_servico, id_estabelecimento, nome, descricao, preco, duracao_min) VALUES
(1, 1, 'Manicure', 'Cuidados com as unhas das mãos', 40.00, 30),
(2, 1, 'Corte de cabelo', 'Corte e finalização', 80.00, 60),
(3, 1, 'Coloração capilar', 'Aplicação de coloração', 150.00, 120),
(4, 2, 'Manicure', 'Cuidados com as unhas das mãos', 45.00, 30),
(5, 2, 'Design de sobrancelhas', 'Modelagem de sobrancelhas', 55.00, 30),
(6, 2, 'Hidratação capilar', 'Tratamento de hidratação', 100.00, 60);

-- 7. Profissional x serviço: relacionamento N:N, sem pares duplicados.
INSERT INTO profissional_servico (id_profissional, id_servico) VALUES
(1, 1), (1, 2), (2, 2), (2, 3), (3, 4), (3, 5), (4, 5), (4, 6);

-- 8. Especialidades: um valor por registro, sem listas em uma célula.
INSERT INTO profissional_especialidade (id_profissional, especialidade) VALUES
(1, 'Manicure'), (1, 'Corte de cabelo'), (2, 'Coloração'), (2, 'Corte de cabelo'),
(3, 'Manicure'), (3, 'Sobrancelhas'), (4, 'Sobrancelhas'), (4, 'Tratamentos capilares');

-- 9. Horários de funcionamento: 1=segunda-feira, 7=domingo.
INSERT INTO horario_funcionamento (id_estabelecimento, dia_semana, hora_inicio, hora_fim) VALUES
(1, 1, '08:00', '18:00'), (1, 2, '08:00', '18:00'),
(1, 5, '08:00', '18:00'), (1, 6, '08:00', '13:00'),
(2, 1, '09:00', '18:00'), (2, 2, '09:00', '18:00'),
(2, 5, '09:00', '18:00'), (2, 6, '09:00', '14:00');

-- 10. Disponibilidades: períodos compatíveis com os horários dos salões.
INSERT INTO disponibilidade (id_profissional, data, hora_inicio, hora_fim, disponivel) VALUES
(1, '2026-11-27', '08:00', '18:00', TRUE),
(2, '2026-11-27', '08:00', '18:00', TRUE),
(1, '2026-11-28', '08:00', '13:00', TRUE),
(3, '2026-11-28', '09:00', '14:00', TRUE),
(4, '2026-11-28', '09:00', '14:00', TRUE),
(1, '2026-11-30', '08:00', '18:00', TRUE),
(2, '2026-12-01', '08:00', '18:00', TRUE),
(3, '2026-12-01', '09:00', '18:00', TRUE),
(4, '2026-12-01', '09:00', '18:00', TRUE),
(4, '2026-11-30', '09:00', '12:00', FALSE);

-- 11. Agendamentos: clientes, profissionais e serviços do mesmo salão.
-- Os pares profissional/serviço existem na tabela associativa.
INSERT INTO agendamento
(id_agendamento, id_cliente, id_profissional, id_servico, data, hora_inicio, hora_fim,
 valor_previsto, status, observacoes, anotacoes_atendimento) VALUES
(1, 1, 1, 1, '2026-11-27', '09:00', '09:30', 40.00, 'concluido', NULL, 'Atendimento realizado.'),
(2, 2, 2, 3, '2026-11-27', '10:00', '12:00', 150.00, 'concluido', NULL, 'Coloração finalizada.'),
(3, 3, 1, 2, '2026-11-28', '10:00', '11:00', 80.00, 'cancelado', 'Cancelamento solicitado.', NULL),
(4, 4, 3, 4, '2026-11-28', '09:00', '09:30', 45.00, 'concluido', NULL, 'Atendimento realizado.'),
(5, 5, 4, 6, '2026-11-28', '10:00', '11:00', 100.00, 'concluido', NULL, 'Hidratação realizada.'),
(6, 1, 1, 2, '2026-11-30', '15:00', '16:00', 80.00, 'confirmado', 'Preferência por corte curto.', NULL),
(7, 2, 2, 3, '2026-12-01', '09:00', '11:00', 150.00, 'pendente', NULL, NULL),
(8, 4, 3, 5, '2026-12-01', '10:00', '10:30', 55.00, 'confirmado', NULL, NULL),
(9, 5, 4, 6, '2026-12-01', '11:00', '12:00', 100.00, 'pendente', NULL, NULL);

-- 12. Pagamentos: inclui pagamento parcelado em dois registros e pendências.
INSERT INTO pagamento (id_agendamento, valor, data_pagamento, forma_pagamento, situacao) VALUES
(1, 40.00, '2026-11-27', 'PIX', 'pago'),
(2, 100.00, '2026-11-27', 'PIX', 'pago'),
(2, 50.00, '2026-11-27', 'Cartão', 'pago'),
(4, 45.00, '2026-11-28', 'Dinheiro', 'pago'),
(5, 100.00, '2026-11-28', 'Cartão', 'pago'),
(7, 150.00, NULL, 'PIX', 'pendente'),
(9, 100.00, NULL, 'PIX', 'pendente');

-- 13. Histórico: mudanças de status com identificação do responsável.
INSERT INTO historico_agendamento
(id_agendamento, id_usuario, data_hora_alteracao, status_anterior, status_novo,
 data_hora_anterior, data_hora_nova, motivo) VALUES
(1, 3, '2026-11-27 09:30', 'confirmado', 'concluido', '2026-11-27 09:00', '2026-11-27 09:00', 'Atendimento finalizado.'),
(2, 2, '2026-11-27 12:00', 'confirmado', 'concluido', '2026-11-27 10:00', '2026-11-27 10:00', 'Atendimento finalizado.'),
(3, 2, '2026-11-27 16:00', 'confirmado', 'cancelado', '2026-11-28 10:00', NULL, 'Solicitação da cliente.'),
(4, 5, '2026-11-28 09:30', 'confirmado', 'concluido', '2026-11-28 09:00', '2026-11-28 09:00', 'Atendimento finalizado.'),
(5, 4, '2026-11-28 11:00', 'confirmado', 'concluido', '2026-11-28 10:00', '2026-11-28 10:00', 'Atendimento finalizado.'),
(6, 2, '2026-11-29 14:00', 'pendente', 'confirmado', '2026-11-30 15:00', '2026-11-30 15:00', 'Confirmação do horário.'),
(8, 4, '2026-11-30 10:00', 'pendente', 'confirmado', '2026-12-01 10:00', '2026-12-01 10:00', 'Confirmação do horário.');

-- Ajuste dos geradores IDENTITY das tabelas que receberam IDs explícitos.
-- Evita colisões nas futuras inserções com identificadores automáticos.
ALTER TABLE estabelecimento ALTER COLUMN id_estabelecimento RESTART WITH 3;
ALTER TABLE usuario ALTER COLUMN id_usuario RESTART WITH 7;
ALTER TABLE cliente ALTER COLUMN id_cliente RESTART WITH 7;
ALTER TABLE profissional ALTER COLUMN id_profissional RESTART WITH 5;
ALTER TABLE servico ALTER COLUMN id_servico RESTART WITH 7;
ALTER TABLE agendamento ALTER COLUMN id_agendamento RESTART WITH 10;

COMMIT;

-- Conferência final: quantidade de registros por tabela.
SELECT 'agendamento' AS tabela, COUNT(*) AS registros FROM agendamento
UNION ALL SELECT 'cep_localidade', COUNT(*) FROM cep_localidade
UNION ALL SELECT 'cliente', COUNT(*) FROM cliente
UNION ALL SELECT 'disponibilidade', COUNT(*) FROM disponibilidade
UNION ALL SELECT 'estabelecimento', COUNT(*) FROM estabelecimento
UNION ALL SELECT 'historico_agendamento', COUNT(*) FROM historico_agendamento
UNION ALL SELECT 'horario_funcionamento', COUNT(*) FROM horario_funcionamento
UNION ALL SELECT 'pagamento', COUNT(*) FROM pagamento
UNION ALL SELECT 'profissional', COUNT(*) FROM profissional
UNION ALL SELECT 'profissional_especialidade', COUNT(*) FROM profissional_especialidade
UNION ALL SELECT 'profissional_servico', COUNT(*) FROM profissional_servico
UNION ALL SELECT 'servico', COUNT(*) FROM servico
UNION ALL SELECT 'usuario', COUNT(*) FROM usuario
ORDER BY tabela;
