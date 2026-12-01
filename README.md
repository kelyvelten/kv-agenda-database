# KV Agenda | Banco de Dados Relacional

**Projeto de portfólio · PostgreSQL 17 · SQL · Modelagem relacional (3FN)**

Protótipo acadêmico de banco de dados para gestão de salões de beleza e estética. Os cinco scripts foram executados em ambiente local via pgAdmin 4, durante as atividades práticas da graduação em Análise e Desenvolvimento de Sistemas.

## 1. Descrição do projeto

O KV Agenda é um projeto acadêmico da disciplina de Modelagem de Banco de Dados, destinado à gestão de agendamentos de salões de beleza e estabelecimentos de estética. O sistema organiza clientes, profissionais, serviços, horários, pagamentos e históricos de alterações, permitindo consultas operacionais e gerenciais.

O projeto foi desenvolvido desde a definição do minimundo até a implementação do modelo lógico normalizado até a Terceira Forma Normal (3FN), com aplicação dos comandos SQL CREATE, INSERT, SELECT, UPDATE e DELETE.

## 2. Ambiente e pré-requisitos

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

## 3. Estrutura do modelo lógico

O banco possui 13 tabelas e 77 atributos:

- cep_localidade e estabelecimento: localidades e dados dos salões;
- usuario, cliente e profissional: acessos e cadastros;
- servico, profissional_servico e profissional_especialidade: serviços e habilitações;
- horario_funcionamento e disponibilidade: organização dos horários;
- agendamento, pagamento e historico_agendamento: atendimentos, registros financeiros e rastreabilidade.

O modelo utiliza chaves primárias simples e compostas, chaves estrangeiras, restrições NOT NULL, UNIQUE e CHECK, valores DEFAULT, identificadores IDENTITY e índices. Uma chave estrangeira composta em agendamento garante a existência do vínculo entre profissional e serviço.

Cada agendamento corresponde a um cliente, um profissional e um serviço. São permitidos pagamentos parciais, e o preço acordado é preservado mesmo após reajustes no cadastro do serviço. Os dados de demonstração são fictícios e as contas de usuário estão inativas.

### Diagrama Entidade-Relacionamento

[![DER lógico do KV Agenda](DER_KV_Agenda.png)](DER_KV_Agenda.png)

[Arquivo-fonte Graphviz](DER_KV_Agenda.dot) · 18 relacionamentos representados no DER lógico. O DDL também declara a chave estrangeira composta de `agendamento` para `profissional_servico`, não desenhada como ligação separada no DER. Os tipos temporais do diagrama foram alinhados à nomenclatura `TIMESTAMP` do PostgreSQL.

## 4. Ordem de execução dos scripts

No pgAdmin 4, conecte-se ao servidor, clique com o botão direito em Databases, selecione Create > Database e crie o banco kv_agenda_db. Abra o Query Tool desse banco. Utilize Open File para abrir cada arquivo e F5 para executar o script completo, na seguinte ordem:

1. 01_criacao_tabelas.sql: cria as 13 tabelas, restrições e índices. A consulta final lista as tabelas criadas.
2. 02_insercao_dados.sql: popula as tabelas respeitando a ordem das dependências e insere 83 registros fictícios. A consulta final apresenta as quantidades por tabela.
3. 03_consultas.sql: executa cinco consultas exploratórias sobre agenda, serviços por profissional, histórico de cliente, valores recebidos e saldos a receber. Utiliza JOIN, WHERE, ORDER BY, LIMIT e funções de agregação.
4. 04_atualizacao_dados.sql: atualiza o telefone de Maria, reajusta o preço da coloração para R$ 165,00 e confirma o agendamento de Juliana, registrando a alteração no histórico.
5. 05_exclusao_dados.sql: exclui a cliente Sofia sem agendamentos, um vínculo profissional-serviço sem agendamentos associados e um bloqueio de disponibilidade sem atendimentos sobrepostos.

Execute os scripts 01, 02, 04 e 05 uma única vez em uma base de demonstração recém-criada, na ordem indicada. O script 03 pode ser repetido, pois não altera registros. Para visualizar cada consulta separadamente, selecione seu bloco no editor e pressione F5.

## 5. Validação e resultados esperados

A execução no PostgreSQL por meio do pgAdmin confirmou a criação das 13 tabelas, o povoamento e os resultados finais dos scripts de consulta, atualização e exclusão.

Na carga inicial, são previstos 83 registros. A consulta financeira prevê R$ 335,00 recebidos em novembro de 2026. A consulta de saldos a receber retornou quatro agendamentos, totalizando R$ 385,00 antes das modificações. Após o UPDATE, a consulta de conferência retorna três linhas. Após o DELETE, as três verificações retornam zero registros restantes para os itens selecionados. O total final previsto é de 81 registros, considerando a inclusão de um histórico e a exclusão de três registros.

## 6. Integridade e considerações finais

Os scripts de modificação utilizam WHERE, transações BEGIN e COMMIT e consultas de conferência. As exclusões incluem NOT EXISTS para verificar dependências ou sobreposição de horários, preservando agendamentos, pagamentos e históricos existentes. Em caso de erro dentro de uma transação ainda aberta, execute ROLLBACK antes de corrigir e tentar novamente.

O banco constitui uma base acadêmica funcional. Para uso em produção, ainda são necessários testes adicionais de integridade, validação de conflitos de horários, isolamento entre estabelecimentos, controle de permissões e automatização do histórico de alterações. A execução bem-sucedida dos exemplos não comprova, isoladamente, todas essas regras de negócio.


## 7. Escopo e evolução

Este repositório contém apenas a camada de banco de dados demonstrativa, não uma aplicação web completa. A publicação não inclui dados reais de clientes, senhas de acesso, arquivos de configuração local nem documentos acadêmicos pessoais.

Próximas melhorias: testes automatizados das restrições, prevenção de sobreposição de horários, isolamento entre estabelecimentos, controle de acesso e integração com uma aplicação.

Projeto desenvolvido como exercício acadêmico com apoio de IA na elaboração dos modelos e scripts, e execução e conferência no PostgreSQL local.
