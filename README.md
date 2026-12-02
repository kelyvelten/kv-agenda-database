# KV Agenda | Da rotina de um salão à modelagem de dados

**Case de portfólio · PostgreSQL 17 · SQL · Modelagem relacional**

Como organizar clientes, profissionais, serviços, horários e pagamentos em uma base que permita acompanhar cada atendimento? O KV Agenda transforma esse cenário de gestão em um banco relacional demonstrativo, desenvolvido na graduação em Análise e Desenvolvimento de Sistemas.

**Entrega:** 13 tabelas, 5 scripts SQL e um Diagrama Entidade-Relacionamento (DER), com dados fictícios e execução local documentada no pgAdmin 4.

**Autoria:** Kely Velten de Souza. Projeto acadêmico desenvolvido com apoio de IA na elaboração dos modelos e scripts, com execução e conferência no PostgreSQL local.

[Problema](#problema) · [Solução](#solucao) · [Decisões](#decisoes) · [Resultados](#resultados) · [Evolução](#evolucao) · [Documentação técnica](#documentacao-tecnica)

<a id="problema"></a>
## O problema de gestão

No cenário proposto, a recepção precisa relacionar informações que fazem parte do mesmo atendimento: quem é o cliente, qual serviço foi escolhido, quem pode realizá-lo, quando acontecerá e quanto ainda falta receber.

O desafio de modelagem é manter essas relações consistentes ao longo das mudanças da rotina. Um reajuste na tabela de serviços, por exemplo, não deve alterar o preço já combinado em um agendamento. Da mesma forma, um atendimento pode ser quitado em mais de um pagamento.

Essas necessidades orientam o projeto acadêmico; não representam um diagnóstico ou resultados medidos em um estabelecimento real.

<a id="solucao"></a>
## A solução construída

A entrega é a camada de banco de dados do KV Agenda. O trabalho parte da definição do minimundo — a descrição do cenário e de suas regras —, passa pela modelagem relacional até a Terceira Forma Normal (3FN) e chega à implementação em SQL.

O modelo conecta cadastros, agenda, pagamentos e histórico de alterações. Cinco consultas demonstram como esses dados podem responder a perguntas da operação:

| Pergunta da gestão | Consulta implementada |
| --- | --- |
| Quais atendimentos estão pendentes ou confirmados? | Agenda com cliente, profissional, serviço e estabelecimento. |
| Quais serviços cada profissional oferece? | Relação de serviços, preços e duração por profissional. |
| Quais atendimentos uma cliente já agendou? | Histórico de agendamentos filtrado pelo identificador da cliente. |
| Quanto foi efetivamente recebido no mês? | Soma dos pagamentos realizados por estabelecimento. |
| Quanto falta receber de cada atendimento? | Valor previsto menos pagamentos realizados, excluindo agendamentos cancelados. |

[Consultar o SQL dessas cinco perguntas](03_consultas.sql).

<a id="decisoes"></a>
## Decisões de modelagem e seus motivos

| Necessidade | Decisão implementada | Consequência no modelo |
| --- | --- | --- |
| Relacionar profissionais aos serviços que oferecem. | Tabela associativa `profissional_servico` e chave estrangeira composta em `agendamento`. | O agendamento exige um vínculo profissional–serviço existente. |
| Preservar o preço combinado após um reajuste. | Armazenar `valor_previsto` no agendamento, separado de `servico.preco`. | O exemplo altera a coloração de R$ 150,00 para R$ 165,00 sem modificar o valor dos agendamentos existentes. |
| Permitir pagamentos parciais. | Relacionar vários registros de `pagamento` a um agendamento. | A consulta soma apenas pagamentos com situação `pago` e calcula o saldo restante. |
| Cadastrar uma cliente sem exigir conta de acesso. | Tornar `cliente.id_usuario` opcional. | O cadastro operacional pode existir antes de uma conta de usuário. |
| Registrar mudanças de status. | Usar `historico_agendamento` com responsável, momento e motivo; no exemplo de confirmação, gravar o histórico junto ao UPDATE. | A alteração demonstrada fica rastreável; o histórico geral ainda não é automático. |
| Evitar listas de especialidades em um único campo. | Criar `profissional_especialidade`, com uma especialidade por registro. | O modelo permite múltiplas especialidades sem armazená-las como texto concatenado. |

As decisões podem ser examinadas nos scripts de [criação](01_criacao_tabelas.sql), [consultas](03_consultas.sql) e [atualização](04_atualizacao_dados.sql).

<a id="resultados"></a>
## Resultados da demonstração

A documentação de execução local registra a criação, o povoamento, as consultas e as modificações no PostgreSQL via pgAdmin 4. Os números abaixo descrevem a base fictícia e os resultados documentados ou esperados dos scripts.

| Evidência | Resultado da demonstração | Onde conferir |
| --- | --- | --- |
| Estrutura implementada | 13 tabelas e 77 atributos. | [Criação das tabelas](01_criacao_tabelas.sql) e [DER](DER_KV_Agenda.png). |
| Carga inicial | 83 registros fictícios. | [Inserção e contagem por tabela](02_insercao_dados.sql). |
| Recebimentos em novembro de 2026 | R$ 335,00 no total. | Consulta 4 de [consultas](03_consultas.sql). |
| Saldos a receber antes das modificações | 4 agendamentos, somando R$ 385,00. | Consulta 5 de [consultas](03_consultas.sql). |
| Atualizações demonstradas | Telefone alterado, preço reajustado e agendamento confirmado com histórico. | [Atualização e conferência](04_atualizacao_dados.sql). |
| Exclusões condicionais | 3 registros selecionados removidos; total final previsto de 81 registros, considerando também o histórico incluído. | [Exclusão e conferência](05_exclusao_dados.sql). |

O resultado do projeto é uma base acadêmica executável que demonstra a tradução de necessidades operacionais em tabelas, relacionamentos, restrições e consultas. Não foram medidos redução de tempo, aumento de faturamento ou outros impactos em uma operação real.

<a id="evolucao"></a>
## Aprendizados e próximos passos

O case exercita a ligação entre processos administrativos e tecnologia: distinguir preço de catálogo de valor acordado, separar agendamento de recebimento e converter perguntas da gestão em consultas SQL.

Também evidencia um limite importante da implementação: criar tabelas e executar exemplos com sucesso não comprova todas as regras necessárias para uma aplicação em produção.

A evolução proposta é:

1. **Validar a integridade:** automatizar testes das restrições e das operações de alteração.
2. **Completar as regras da agenda:** impedir sobreposição de atendimentos e validar disponibilidade e horário de funcionamento.
3. **Garantir consistência entre estabelecimentos e permissões de acesso:** impedir vínculos indevidos entre dados de salões diferentes.
4. **Automatizar o histórico e integrar a uma aplicação:** ampliar a rastreabilidade e construir os fluxos de uso sobre a base.

**Escopo atual:** protótipo acadêmico da camada de dados. A aplicação web e as garantias adicionais para produção são etapas futuras.

---

<a id="documentacao-tecnica"></a>
## Documentação técnica

As instruções de ambiente, estrutura, execução e conferência estão preservadas abaixo.

### 1. Descrição do projeto

O KV Agenda é um projeto acadêmico da disciplina de Modelagem de Banco de Dados, destinado à gestão de agendamentos de salões de beleza e estabelecimentos de estética. O sistema organiza clientes, profissionais, serviços, horários, pagamentos e históricos de alterações, permitindo consultas operacionais e gerenciais.

O projeto foi desenvolvido desde a definição do minimundo até a implementação do modelo lógico normalizado até a Terceira Forma Normal (3FN), com aplicação dos comandos SQL CREATE, INSERT, SELECT, UPDATE e DELETE.

### 2. Ambiente e pré-requisitos

- Sistema operacional utilizado: Windows.
- SGBD: PostgreSQL 17.12.
- Ferramenta de gerenciamento: pgAdmin 4.
- Servidor: localhost.
- Porta: 5432.
- Usuário local: postgres (ou usuário autorizado).
- Banco de dados: kv_agenda_db.
- Schema: public.
- Codificação recomendada: UTF-8.

A senha deve ser definida durante a configuração do servidor e não deve ser incluída nos scripts nem compartilhada no repositório. Utilize autenticação por senha e mantenha a configuração de segurança ativa.

### 3. Estrutura do modelo lógico

O banco possui 13 tabelas e 77 atributos:

- cep_localidade e estabelecimento: localidades e dados dos salões;
- usuario, cliente e profissional: acessos e cadastros;
- servico, profissional_servico e profissional_especialidade: serviços e habilitações;
- horario_funcionamento e disponibilidade: organização dos horários;
- agendamento, pagamento e historico_agendamento: atendimentos, registros financeiros e rastreabilidade.

O modelo utiliza chaves primárias simples e compostas, chaves estrangeiras, restrições NOT NULL, UNIQUE e CHECK, valores DEFAULT, identificadores IDENTITY e índices. Uma chave estrangeira composta em agendamento garante a existência do vínculo entre profissional e serviço.

Cada agendamento corresponde a um cliente, um profissional e um serviço. São permitidos pagamentos parciais, e o preço acordado é preservado mesmo após reajustes no cadastro do serviço. Os dados de demonstração são fictícios e as contas de usuário estão inativas.

#### Diagrama Entidade-Relacionamento

[![DER lógico do KV Agenda](DER_KV_Agenda.png)](DER_KV_Agenda.png)

[Arquivo-fonte Graphviz](DER_KV_Agenda.dot) · 18 relacionamentos representados no DER lógico. O DDL também declara a chave estrangeira composta de `agendamento` para `profissional_servico`, não desenhada como ligação separada no DER. Os tipos temporais do diagrama foram alinhados à nomenclatura `TIMESTAMP` do PostgreSQL.

### 4. Ordem de execução dos scripts

No pgAdmin 4, conecte-se ao servidor, clique com o botão direito em Databases, selecione Create > Database e crie o banco kv_agenda_db. Abra o Query Tool desse banco. Utilize Open File para abrir cada arquivo e F5 para executar o script completo, na seguinte ordem:

1. 01_criacao_tabelas.sql: cria as 13 tabelas, restrições e índices. A consulta final lista as tabelas criadas.
2. 02_insercao_dados.sql: popula as tabelas respeitando a ordem das dependências e insere 83 registros fictícios. A consulta final apresenta as quantidades por tabela.
3. 03_consultas.sql: executa cinco consultas exploratórias sobre agenda, serviços por profissional, histórico de cliente, valores recebidos e saldos a receber. Utiliza JOIN, WHERE, ORDER BY, LIMIT e funções de agregação.
4. 04_atualizacao_dados.sql: atualiza o telefone de Maria, reajusta o preço da coloração para R$ 165,00 e confirma o agendamento de Juliana, registrando a alteração no histórico.
5. 05_exclusao_dados.sql: exclui a cliente Sofia sem agendamentos, um vínculo profissional-serviço sem agendamentos associados e um bloqueio de disponibilidade sem atendimentos sobrepostos.

Execute os scripts 01, 02, 04 e 05 uma única vez em uma base de demonstração recém-criada, na ordem indicada. O script 03 pode ser repetido, pois não altera registros. Para visualizar cada consulta separadamente, selecione seu bloco no editor e pressione F5.

### 5. Validação e resultados esperados

A execução no PostgreSQL por meio do pgAdmin confirmou a criação das 13 tabelas, o povoamento e os resultados finais dos scripts de consulta, atualização e exclusão.

Na carga inicial, são previstos 83 registros. A consulta financeira prevê R$ 335,00 recebidos em novembro de 2026. A consulta de saldos a receber retornou quatro agendamentos, totalizando R$ 385,00 antes das modificações. Após o UPDATE, a consulta de conferência retorna três linhas. Após o DELETE, as três verificações retornam zero registros restantes para os itens selecionados. O total final previsto é de 81 registros, considerando a inclusão de um histórico e a exclusão de três registros.

### 6. Integridade e considerações finais

Os scripts de modificação utilizam WHERE, transações BEGIN e COMMIT e consultas de conferência. As exclusões incluem NOT EXISTS para verificar dependências ou sobreposição de horários, preservando agendamentos, pagamentos e históricos existentes. Em caso de erro dentro de uma transação ainda aberta, execute ROLLBACK antes de corrigir e tentar novamente.

O banco constitui uma base acadêmica funcional. Para uso em produção, ainda são necessários testes adicionais de integridade, validação de conflitos de horários, isolamento entre estabelecimentos, controle de permissões e automatização do histórico de alterações. A execução bem-sucedida dos exemplos não comprova, isoladamente, todas essas regras de negócio.


### 7. Escopo e evolução

Este repositório contém apenas a camada de banco de dados demonstrativa, não uma aplicação web completa. A publicação não inclui dados reais de clientes, senhas de acesso, arquivos de configuração local nem documentos acadêmicos pessoais.

Próximas melhorias: testes automatizados das restrições, prevenção de sobreposição de horários, isolamento entre estabelecimentos, controle de acesso e integração com uma aplicação.

Projeto desenvolvido como exercício acadêmico com apoio de IA na elaboração dos modelos e scripts, e execução e conferência no PostgreSQL local.
