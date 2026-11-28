# Catálogo de requisitos funcionais
## Plataforma para Psicólogos

**Etapa 2 | Entrega 1/7 | Versão 1.1 | Alinhado aos artefatos estabilizados**

## 1. Objetivo e convenções

Este catálogo converte as necessidades da plataforma em ações observáveis, com ator, objeto da ação e resultado esperado. O conteúdo mantém o escopo de identidade e acesso, administração, psicólogos, clientes/pacientes, agenda, atendimento conceitual e inovação por **Central de Notificações Multicanal**.

As interfaces operacionais são **Administrador, Psicólogo, Atendente e Cliente/paciente**. Atendente é materializado por uma conta concreta `Administrador` com perfil `Atendente` e permissões RBAC restritas, sem nova classe de domínio e sem privilégios administrativos implícitos. `ClientePaciente` é especialização Joined de `Usuario` e possui conta própria. **Serviços Externos** limita-se à integração técnica de e-mail e push por inversão de dependência; a Aplicação seleciona o contrato Strategy pelo enum, sem dependência do domínio para Infraestrutura.

A modelagem utiliza exclusivamente dados fictícios. Prontuário clínico real, financeiro e teleatendimento integrado permanecem fora do escopo.

Prioridade **Alta** indica comportamento essencial à execução dos fluxos e às restrições definidas. **Média** indica apoio operacional que pode ser detalhado depois dos fluxos essenciais. A prioridade organiza o trabalho e não retira requisitos deste escopo.

A origem é registrada em cada RF pelos itens ESC do escopo, pelos termos GL e regras RGL do glossário ou pelos artefatos estruturais estabilizados. Dependências representam comportamentos prévios ou condições necessárias; não determinam a ordem de implementação.

Os códigos CU são identificadores provisórios de casos relacionados, reservados para detalhamento nas próximas entregas. O catálogo da seção 10 informa os nomes. Sua presença não significa que fluxos textuais ou diagramas de casos de uso já tenham sido concluídos.

| Módulo | Requisitos |
|---|---|
| Identidade e acesso | RF-001 a RF-015 |
| Administração e auditoria | RF-016 a RF-018 |
| Psicólogos | RF-019 a RF-023 |
| Clientes/pacientes e vínculos | RF-024 a RF-031 |
| Agenda | RF-032 a RF-041 |
| Atendimento conceitual | RF-042 a RF-045 |
| Central de Notificações Multicanal | RF-046 a RF-051 |

**Condições comuns:** toda ação protegida depende de autenticação e autorização. O alcance administrativo não concede leitura automática do histórico profissional. O Psicólogo opera a própria agenda e acessa somente clientes vinculados e conteúdo autorizado. Atendente observa os limites de suas permissões; Cliente/paciente acessa somente os próprios dados.

## 2. Identidade e acesso

### RF-001 — Autenticar usuário
O sistema deverá autenticar o usuário que informar `email` e senha válidos de uma conta com `ativo = true` e `bloqueado = false`, iniciando uma sessão identificada. Credenciais inválidas ou conta bloqueada deverão resultar em recusa de acesso.

**Ator:** Administrador, Psicólogo, Atendente ou Cliente/paciente | **Prioridade:** Alta  
**Origem:** ESC-01; ESC-03; RGL-01; `Usuario`.  
**Dependências:** Conta previamente cadastrada e apta ao acesso.  
**Caso relacionado:** CU-01

### RF-002 — Encerrar sessão
O sistema deverá encerrar a sessão quando o usuário solicitar a saída, impedindo que essa sessão continue executando operações protegidas.

**Ator:** Administrador, Psicólogo, Atendente ou Cliente/paciente | **Prioridade:** Alta  
**Origem:** ESC-01.  
**Dependências:** RF-001.  
**Caso relacionado:** CU-02

### RF-003 — Cadastrar conta de acesso
O sistema deverá cadastrar conta para Administrador, Psicólogo, Atendente ou Cliente/paciente por administrativo autorizado, com `nome`, `email`, `cpf` e `senhaHash`, recusando e-mail ou CPF duplicados e exigindo um perfil inicial explicitamente selecionado. Para Administrador e Atendente, `cargo` será obrigatório; Atendente usará uma instância de `Administrador` com `cargo = "Atendente"` e perfil RBAC correspondente. A conta iniciará inativa e bloqueada, com `motivoBloqueio = "Cadastro pendente de ativação"`, sem exibir senha nem conceder permissões implícitas adicionais. Psicólogo e ClientePaciente somente estarão aptos à ativação após RF-019 ou RF-024, respectivamente.

**Ator:** Administrador | **Prioridade:** Alta  
**Origem:** ESC-02; DEC-RF-02; `Usuario.email`, `Usuario.cpf` e `Usuario.senhaHash`.  
**Dependências:** RF-001; RF-015.  
**Caso relacionado:** CU-03

### RF-004 — Consultar conta de acesso
O sistema deverá apresentar ao Administrador autorizado os dados administrativos, `email`, CPF, `cargo` quando a especialização for Administrador, flags `ativo` e `bloqueado`, `motivoBloqueio` quando houver, `criadoEm` e perfis associados, sem exibir senha ou `senhaHash`.

**Ator:** Administrador | **Prioridade:** Alta  
**Origem:** ESC-02; ESC-04; `Usuario`.  
**Dependências:** RF-001; RF-015; conta cadastrada.  
**Caso relacionado:** CU-03

### RF-005 — Atualizar conta de acesso
O sistema deverá salvar as alterações de identificação administrativa da conta selecionada, incluindo `cargo` quando aplicável, preservando a unicidade de `email` e `cpf` e apresentando os dados atualizados. Alterações de perfis e de situação serão tratadas pelos RFs específicos.

**Ator:** Administrador | **Prioridade:** Alta  
**Origem:** ESC-02; `Usuario`.  
**Dependências:** RF-001; RF-015; conta cadastrada.  
**Caso relacionado:** CU-03

### RF-006 — Cadastrar perfil de acesso
O sistema deverá cadastrar um perfil com `nome`, `descricao` e ao menos uma Permissao inicial selecionada, recusando nome duplicado e retornando o perfil criado para configuração de permissões adicionais.

**Ator:** Administrador | **Prioridade:** Alta  
**Origem:** ESC-02; ESC-06; `Perfil.nome UNIQUE`.  
**Dependências:** RF-001; RF-015.  
**Caso relacionado:** CU-04

### RF-007 — Consultar perfil de acesso
O sistema deverá apresentar ao Administrador autorizado o nome, a descrição e as permissões do perfil selecionado.

**Ator:** Administrador | **Prioridade:** Média  
**Origem:** ESC-02; ESC-06.  
**Dependências:** RF-001; RF-015; perfil cadastrado.  
**Caso relacionado:** CU-04

### RF-008 — Atualizar nome de perfil de acesso
O sistema deverá salvar o novo nome informado para um perfil existente, preservando sua unicidade e as associações a usuários e permissões.

**Ator:** Administrador | **Prioridade:** Média  
**Origem:** ESC-06; `Perfil.nome UNIQUE`.  
**Dependências:** RF-001; RF-015; perfil cadastrado.  
**Caso relacionado:** CU-04

### RF-009 — Associar perfil a usuário
O sistema deverá associar um perfil à conta indicada, inclusive à conta RBAC de Atendente ou à conta de ClientePaciente, sem duplicar o par em `UsuarioPerfil` e mantendo ao menos um perfil por usuário após a configuração inicial.

**Ator:** Administrador | **Prioridade:** Alta  
**Origem:** ESC-02; ESC-06; RGL-02; associação N:M Usuario–Perfil.  
**Dependências:** RF-001; RF-015; conta e perfil cadastrados.  
**Caso relacionado:** CU-04

### RF-010 — Remover associação de perfil
O sistema deverá remover a associação entre a conta e o perfil indicados, deixando de considerar suas permissões nas próximas verificações. A remoção deverá ser recusada se deixar o usuário sem o mínimo de um perfil.

**Ator:** Administrador | **Prioridade:** Alta  
**Origem:** ESC-06; RGL-02; multiplicidade Usuario `1..*` Perfil.  
**Dependências:** RF-001; RF-015; associação existente.  
**Caso relacionado:** CU-04

### RF-011 — Conceder permissão a perfil
O sistema deverá associar uma permissão previamente definida ao perfil indicado, sem duplicar o par em `PerfilPermissao`. A concessão não deverá contornar as restrições profissionais e de vínculo.

**Ator:** Administrador | **Prioridade:** Alta  
**Origem:** ESC-04; ESC-06; RGL-02; associação N:M Perfil–Permissao.  
**Dependências:** RF-001; RF-015; perfil e permissão definidos.  
**Caso relacionado:** CU-04

### RF-012 — Revogar permissão de perfil
O sistema deverá retirar do perfil indicado a permissão selecionada, deixando de considerá-la nas próximas verificações. A revogação deverá ser recusada se deixar o perfil sem o mínimo de uma permissão.

**Ator:** Administrador | **Prioridade:** Alta  
**Origem:** ESC-04; ESC-06; RGL-02; multiplicidade Perfil `1..*` Permissao.  
**Dependências:** RF-001; RF-015; concessão existente.  
**Caso relacionado:** CU-04

### RF-013 — Ativar e desbloquear conta de acesso
O sistema deverá definir `ativo = true` e `bloqueado = false` somente para conta cuja especialização concreta esteja completa: Administrador com `cargo`, Psicologo com CRP e ao menos uma área, ou ClientePaciente cadastrado. A ativação não concederá permissões adicionais e limpará `motivoBloqueio` quando não houver outro bloqueio vigente.

**Ator:** Administrador | **Prioridade:** Alta  
**Origem:** ESC-03; `Usuario.ativo` e `Usuario.bloqueado`.  
**Dependências:** RF-001; RF-015; conta cadastrada.  
**Caso relacionado:** CU-03

### RF-014 — Bloquear conta de acesso
O sistema deverá definir `bloqueado = true`, registrar `motivoBloqueio` obrigatório e não vazio nessa ação e impedir novas autenticações e operações protegidas, inclusive em sessões abertas, sem apagar registros. O atributo permanece opcional no modelo relacional apenas para admitir ausência de motivo quando não houver bloqueio vigente.

**Ator:** Administrador | **Prioridade:** Alta  
**Origem:** ESC-03; RGL-01; `Usuario.bloqueado` e `Usuario.motivoBloqueio`.  
**Dependências:** RF-001; RF-015; conta cadastrada.  
**Caso relacionado:** CU-03

### RF-015 — Verificar autorização de operação
O sistema deverá decidir, antes de cada operação protegida, se a conta ativa e desbloqueada possui especialização concreta completa e se os perfis, as permissões, o alcance dos dados e o vínculo aplicável permitem a ação. Em caso negativo, deverá recusá-la sem expor dados nem efetivar a operação.

**Ator:** Administrador, Psicólogo, Atendente ou Cliente/paciente | **Prioridade:** Alta  
**Origem:** ESC-04; RGL-01 a RGL-03; RBAC de Usuario–Perfil–Permissao.  
**Dependências:** RF-001; permissões e vínculos aplicáveis disponíveis.  
**Caso relacionado:** CU-05

## 3. Administração e auditoria

### RF-016 — Consultar painel administrativo
O sistema deverá apresentar ao Administrador autorizado os totais de cadastros, agendamentos e notificações agrupados por situação, sem incluir conteúdo de itens de histórico ou indicadores clínicos.

**Ator:** Administrador | **Prioridade:** Média  
**Origem:** ESC-05; `SituacaoCadastral`, `EstadoAgendamento` e `SituacaoNotificacao`.  
**Dependências:** RF-001; RF-015; dados administrativos existentes.  
**Caso relacionado:** CU-06

### RF-017 — Registrar evento de auditoria
O sistema deverá registrar automaticamente cada alteração efetivada em contas, perfis, permissões, cadastros, vínculos, agenda, atendimento, itens de histórico e notificações, com `usuarioId` do responsável, `dataHora`, `acao`, `recurso` e `detalhes`, sem gravar senhas, `senhaHash` ou conteúdo sensível indevido.

**Ator:** Usuário autenticado ou conta técnica concreta de Administrador usada pela rotina | **Prioridade:** Alta  
**Origem:** ESC-08; RGL-07; DEC-RF-03; `RegistroAuditoria`.  
**Dependências:** RF-001; operação de alteração efetivada.  
**Caso relacionado:** Todos os CUs com alteração

### RF-018 — Consultar eventos de auditoria
O sistema deverá apresentar ao Administrador autorizado os eventos que correspondam aos filtros de período, responsável, ação ou recurso, exibindo somente os metadados registrados.

**Ator:** Administrador | **Prioridade:** Alta  
**Origem:** ESC-08; RGL-07; `RegistroAuditoria`.  
**Dependências:** RF-001; RF-015; RF-017.  
**Caso relacionado:** CU-07

## 4. Psicólogos

### RF-019 — Cadastrar psicólogo
O sistema deverá cadastrar a especialização Joined `Psicologo` vinculada à conta de acesso, com `crp` único e obrigatório e ao menos uma `AreaAtuacao`. O cadastro profissional não deverá criar automaticamente privilégios de acesso.

**Ator:** Administrador | **Prioridade:** Alta  
**Origem:** ESC-09; `Psicologo.crp UNIQUE`; multiplicidade Psicologo `1..*` AreaAtuacao.  
**Dependências:** RF-001; RF-015; RF-003; catálogo de AreaAtuacao previamente disponível.  
**Caso relacionado:** CU-08

### RF-020 — Consultar perfil profissional
O sistema deverá apresentar o perfil solicitado ao Administrador ou ao próprio Psicólogo, incluindo dados herdados de Usuario, CRP, áreas de atuação e abordagens teóricas associadas.

**Ator:** Administrador ou Psicólogo | **Prioridade:** Alta  
**Origem:** ESC-09; `Psicologo`, `AreaAtuacao` e `Abordagem`.  
**Dependências:** RF-001; RF-015; RF-019.  
**Caso relacionado:** CU-08

### RF-021 — Atualizar perfil profissional
O sistema deverá salvar os dados de identificação, contato e CRP do perfil, preservando a unicidade do CRP e sem alterar perfis de acesso ou permissões.

**Ator:** Administrador ou Psicólogo | **Prioridade:** Alta  
**Origem:** ESC-09; RGL-02; `Psicologo.crp UNIQUE`.  
**Dependências:** RF-001; RF-015; RF-019.  
**Caso relacionado:** CU-08

### RF-022 — Gerenciar áreas de atuação e abordagens
O sistema deverá associar ou desfazer associações de `AreaAtuacao` e `Abordagem` ao Psicologo, sem duplicar pares em `PsicologoAreaAtuacao` ou `PsicologoAbordagem`. Toda alteração deverá preservar ao menos uma área por psicólogo; abordagens são opcionais (`0..*`).

**Ator:** Administrador ou Psicólogo | **Prioridade:** Alta  
**Origem:** ESC-09; agregações Psicologo–AreaAtuacao `1..*` e Psicologo–Abordagem `0..*`.  
**Dependências:** RF-001; RF-015; RF-019.  
**Caso relacionado:** CU-08

### RF-023 — Consultar clientes vinculados
O sistema deverá apresentar ao Psicólogo a relação de seus clientes/pacientes com `VinculoProfissional.ativo = true`, mostrando os dados administrativos necessários e a vigência, sem liberar registros de outros profissionais automaticamente.

**Ator:** Psicólogo | **Prioridade:** Alta  
**Origem:** ESC-10; ESC-11; RGL-03; `VinculoProfissional`.  
**Dependências:** RF-001; RF-015; RF-029.  
**Caso relacionado:** CU-09

## 5. Clientes e pacientes

### RF-024 — Cadastrar cliente/paciente
O sistema deverá cadastrar `ClientePaciente` como especialização Joined de `Usuario`, vinculada à conta própria criada por RF-003, com `dataNascimento` e `telefone` opcionais e `situacao` do enum `SituacaoCadastral` (`PENDENTE`, `ATIVO`, `INATIVO`). O Administrador poderá definir a situação inicial coerente com o fluxo cadastral; todos os exemplos deverão ser fictícios.

**Ator:** Administrador | **Prioridade:** Alta  
**Origem:** ESC-12; ESC-13; DEC-RF-02; `ClientePaciente` e `SituacaoCadastral`.  
**Dependências:** RF-001; RF-015; RF-003.  
**Caso relacionado:** CU-10

### RF-025 — Consultar cadastro de cliente/paciente
O sistema deverá apresentar os dados administrativos e a situação ao Administrador, ao Psicólogo com vínculo ativo e permissão, ao Atendente autorizado ou ao próprio Cliente/paciente, limitando cada um ao seu alcance e sem incluir conteúdo profissional de atendimento.

**Ator:** Administrador, Psicólogo, Atendente ou Cliente/paciente | **Prioridade:** Alta  
**Origem:** ESC-11 a ESC-13; RGL-03; herança ClientePaciente–Usuario.  
**Dependências:** RF-001; RF-015; RF-024; vínculo ativo quando aplicável.  
**Caso relacionado:** CU-10

### RF-026 — Atualizar cadastro de cliente/paciente
O sistema deverá salvar as alterações administrativas de `dataNascimento`, `telefone` e dados herdados permitidos, apresentando o cadastro atualizado sem modificar vínculos ou históricos.

**Ator:** Administrador ou próprio Cliente/paciente para campos autorizados | **Prioridade:** Alta  
**Origem:** ESC-12; `ClientePaciente`.  
**Dependências:** RF-001; RF-015; RF-024.  
**Caso relacionado:** CU-10

### RF-027 — Inativar cadastro de cliente/paciente
O sistema deverá definir `situacao = INATIVO`, impedindo novos agendamentos e preservando conta, vínculos e históricos, sem executar DELETE físico.

**Ator:** Administrador | **Prioridade:** Alta  
**Origem:** ESC-13; RGL-09; `SituacaoCadastral.INATIVO`.  
**Dependências:** RF-001; RF-015; RF-024.  
**Caso relacionado:** CU-10

### RF-028 — Ativar ou reativar cadastro de cliente/paciente
O sistema deverá definir `situacao = ATIVO` para cadastro pendente ou inativo, permitindo que novos agendamentos sejam submetidos às demais validações de conta, vínculo, autorização e disponibilidade.

**Ator:** Administrador | **Prioridade:** Média  
**Origem:** ESC-13; RGL-09; `SituacaoCadastral.ATIVO`.  
**Dependências:** RF-001; RF-015; RF-024.  
**Caso relacionado:** CU-10

## 5.1. Vínculos profissionais

### RF-029 — Criar vínculo profissional
O sistema deverá registrar `VinculoProfissional` entre psicólogo e cliente, com `dataInicio`, `dataFim = null` e `ativo = true`, retornando seu identificador sem duplicar vínculo ativo para o mesmo par.

**Ator:** Administrador | **Prioridade:** Alta  
**Origem:** ESC-10; ESC-14; DEC-RF-02; `VinculoProfissional`.  
**Dependências:** RF-001; RF-015; RF-019; RF-024.  
**Caso relacionado:** CU-11

### RF-030 — Consultar vínculos profissionais
O sistema deverá apresentar ao Administrador ou Atendente autorizado os vínculos solicitados, ao Psicólogo os próprios e ao Cliente/paciente os seus, incluindo `dataInicio`, `dataFim` e `ativo`.

**Ator:** Administrador, Psicólogo, Atendente ou Cliente/paciente | **Prioridade:** Alta  
**Origem:** ESC-10; ESC-14; `VinculoProfissional`.  
**Dependências:** RF-001; RF-015; RF-029.  
**Caso relacionado:** CU-11

### RF-031 — Encerrar vínculo profissional
O sistema deverá registrar `dataFim` e definir `ativo = false`, impedindo novos acessos profissionais por essa relação e preservando agendamentos, atendimentos e o próprio histórico do vínculo, sem DELETE físico.

**Ator:** Administrador | **Prioridade:** Alta  
**Origem:** ESC-14; RGL-03 e RGL-09; `VinculoProfissional.dataFim` e `ativo`.  
**Dependências:** RF-001; RF-015; vínculo ativo existente.  
**Caso relacionado:** CU-11

## 6. Agenda e disponibilidade

### RF-032 — Cadastrar disponibilidade semanal
O sistema deverá registrar para o próprio Psicólogo uma janela recorrente com `diaSemana` (`SEGUNDA`, `TERCA`, `QUARTA`, `QUINTA`, `SEXTA`, `SABADO`, `DOMINGO`), `horaInicio`, `horaFim` e `ativa = true`, recusando `horaFim <= horaInicio` pela constraint `chk_disponibilidade_horario`.

**Ator:** Psicólogo | **Prioridade:** Alta  
**Origem:** ESC-15; `Disponibilidade`, `DiaSemana` e `chk_disponibilidade_horario`.  
**Dependências:** RF-001; RF-015; RF-019.  
**Caso relacionado:** CU-12

### RF-033 — Alterar disponibilidade
O sistema deverá salvar alterações de dia, horários ou flag `ativa`, revalidando `chk_disponibilidade_horario` e recusando mudança que deixe agendamento ativo fora da disponibilidade recorrente válida.

**Ator:** Psicólogo | **Prioridade:** Alta  
**Origem:** ESC-15; ESC-20; RGL-05; `Disponibilidade`.  
**Dependências:** RF-001; RF-015; RF-032.  
**Caso relacionado:** CU-12

### RF-034 — Consultar disponibilidade
O sistema deverá apresentar as janelas semanais do profissional e sua projeção no período solicitado ao Administrador, Atendente autorizado ou próprio Psicólogo, indicando `ativa` e os horários ocupados por agendamentos ativos.

**Ator:** Administrador, Psicólogo ou Atendente | **Prioridade:** Alta  
**Origem:** ESC-15; ESC-17; RGL-05; `DiaSemana` e `Disponibilidade.ativa`.  
**Dependências:** RF-001; RF-015; disponibilidade cadastrada.  
**Caso relacionado:** CU-12

### RF-035 — Criar agendamento
O sistema deverá criar agendamento com `inicio`, `fim` e estado inicial `PENDENTE`, para cliente ativo e psicólogo vinculados, somente em janela recorrente disponível, com `fim > inicio` e sem sobreposição para o mesmo profissional ou cliente. Se a validação falhar, deverá recusar a reserva.

**Ator:** Administrador, Psicólogo ou Atendente autorizado | **Prioridade:** Alta  
**Origem:** ESC-16; ESC-20; RGL-03; RGL-05; `EstadoAgendamento` e `chk_agendamento_periodo`.  
**Dependências:** RF-001; RF-015; RF-029; RF-032; cadastro ativo.  
**Caso relacionado:** CU-13

### RF-036 — Consultar agendamentos
O sistema deverá apresentar agendamentos por período, profissional e `EstadoAgendamento`. O Psicólogo verá a própria agenda; Atendente verá apenas o alcance permitido por RBAC; Cliente/paciente verá somente os próprios registros.

**Ator:** Administrador, Psicólogo, Atendente ou Cliente/paciente | **Prioridade:** Alta  
**Origem:** ESC-11; ESC-17; `Agendamento`.  
**Dependências:** RF-001; RF-015; agendamentos existentes.  
**Caso relacionado:** CU-14

### RF-037 — Confirmar agendamento
O sistema deverá alterar de `PENDENTE` para `CONFIRMADO` o agendamento selecionado, sem criar atendimento nem indicar sua realização.

**Ator:** Administrador, Psicólogo ou Atendente autorizado | **Prioridade:** Alta  
**Origem:** ESC-18; RGL-06; `EstadoAgendamento.CONFIRMADO`.  
**Dependências:** RF-001; RF-015; agendamento `PENDENTE`.  
**Caso relacionado:** CU-15

### RF-038 — Cancelar agendamento
O sistema deverá alterar de `PENDENTE` ou `CONFIRMADO` para `CANCELADO`, exigir `motivoCancelamento` não nulo e não vazio conforme `chk_agendamento_motivo_cancelamento`, liberar a reserva e preservar o histórico. Deverá recusar a operação quando houver Atendimento `EM_ANDAMENTO` ou `CONCLUIDO`, mas permiti-la quando o único Atendimento associado estiver `CANCELADO`, sempre com o motivo obrigatório do próprio agendamento.

**Ator:** Administrador, Psicólogo ou Atendente autorizado | **Prioridade:** Alta  
**Origem:** ESC-18; RGL-06; `EstadoAgendamento.CANCELADO` e `chk_agendamento_motivo_cancelamento`.  
**Dependências:** RF-001; RF-015; agendamento `PENDENTE` ou `CONFIRMADO`.  
**Caso relacionado:** CU-16

### RF-039 — Reagendar horário
O sistema deverá alterar `inicio` e `fim` de agendamento `PENDENTE` ou `CONFIRMADO`, mantendo identificador e estado, revalidando vínculo, cadastro ativo, disponibilidade e ausência de conflitos. Deverá recusar a reagendação quando já existir Atendimento associado. Se qualquer validação falhar, deverá manter o intervalo original.

**Ator:** Administrador, Psicólogo ou Atendente autorizado | **Prioridade:** Alta  
**Origem:** ESC-18; RGL-05; `Agendamento` e `chk_agendamento_periodo`.  
**Dependências:** RF-001; RF-015; RF-035; novo intervalo disponível.  
**Caso relacionado:** CU-17

### RF-040 — Consultar próprios agendamentos do cliente/paciente
O sistema deverá permitir que Cliente/paciente autenticado consulte somente seus próprios agendamentos e respectivos estados (`PENDENTE`, `CONFIRMADO`, `CANCELADO`, `REALIZADO`), sem acessar agendas de outros clientes ou conteúdo profissional de atendimento.

**Ator:** Cliente/paciente | **Prioridade:** Alta  
**Origem:** `ClientePaciente` como Usuario; `Agendamento.clientePacienteId`; `EstadoAgendamento`.  
**Dependências:** RF-001; RF-015; conta própria apta ao acesso.  
**Caso relacionado:** CU-26

### RF-041 — Registrar realização do agendamento
O sistema deverá alterar para `REALIZADO`, na mesma transação da conclusão de RF-044, somente o agendamento cujo atendimento associado tenha sido concluído com sucesso, sem permitir essa alteração para agendamento `CANCELADO` nem para agendamento que já possua outro atendimento.

**Ator:** Psicólogo como responsável pelo atendimento | **Prioridade:** Alta  
**Origem:** ESC-19; DEC-RF-02; `EstadoAgendamento.REALIZADO` e `Atendimento.agendamentoId UNIQUE`.  
**Dependências:** RF-042 e conclusão de RF-044 confirmada na mesma transação de RF-041, com controle de concorrência sobre o agregado.  
**Caso relacionado:** CU-18

## 7. Atendimento conceitual

### RF-042 — Criar registro conceitual de atendimento
O sistema deverá criar `Atendimento` com `agendamentoId` obrigatório e único, `inicio`, `tipo` (`PRESENCIAL` ou `REMOTO`) e `situacao = EM_ANDAMENTO`, derivando profissional e cliente pelo Agendamento. `duracaoMinutos` será opcional e positivo quando informado. A criação deverá incluir, na mesma transação, ao menos um `ItemHistorico` com `dataHora`, `evento` e `descricaoConceitual` estritamente administrativa/conceitual e fictícia. Deverá recusar duplicação, agendamento de outro profissional, sem vínculo ativo, fora dos estados `PENDENTE` ou `CONFIRMADO`, ou que já possua Atendimento.

**Ator:** Psicólogo | **Prioridade:** Alta  
**Origem:** ESC-21; ESC-22; RGL-03 e RGL-04; `Atendimento`, `ItemHistorico` e `agendamentoId UNIQUE`.  
**Dependências:** RF-001; RF-015; RF-035; vínculo ativo.  
**Caso relacionado:** CU-18

### RF-043 — Consultar registro de atendimento
O sistema deverá apresentar `inicio`, `duracaoMinutos`, `tipo`, `situacao`, `motivoCancelamento` e itens de histórico do atendimento somente dentro da autorização profissional e do alcance do usuário, sem expor registros de outros profissionais.

**Ator:** Psicólogo | **Prioridade:** Alta  
**Origem:** ESC-23; RGL-03; `Atendimento` e `ItemHistorico`.  
**Dependências:** RF-001; RF-015; RF-042; vínculo ativo.  
**Caso relacionado:** CU-19

### RF-044 — Atualizar situação e acrescentar item ao histórico
O sistema deverá permitir transições de situação somente a partir de `EM_ANDAMENTO` e acrescentar novos itens sem substituir o histórico anterior. Conclusão exigirá `situacao = CONCLUIDO` e `duracaoMinutos > 0`; cancelamento exigirá `situacao = CANCELADO` e `motivoCancelamento` não vazio conforme `chk_atendimento_motivo_cancelamento`. Após `CONCLUIDO` ou `CANCELADO`, a situação será terminal, embora novos marcos administrativos possam ser acrescentados. Cada item terá `dataHora`, `evento` e `descricaoConceitual`, limitada a marcos administrativos/conceituais fictícios.

**Ator:** Psicólogo | **Prioridade:** Alta  
**Origem:** ESC-22; RGL-03 e RGL-07; composição Atendimento `1..*` ItemHistorico e CHECKs de Atendimento.  
**Dependências:** RF-001; RF-015; RF-042; vínculo ativo.  
**Caso relacionado:** CU-20

### RF-045 — Consultar histórico de atendimentos
O sistema deverá apresentar os atendimentos do cliente selecionado em ordem de data, com seus itens de histórico, limitado ao vínculo ativo, às permissões e ao alcance do usuário, sem liberar automaticamente registros de outros profissionais.

**Ator:** Psicólogo | **Prioridade:** Alta  
**Origem:** ESC-11; ESC-23; RGL-03; `Atendimento` e `ItemHistorico`.  
**Dependências:** RF-001; RF-015; RF-042; vínculo ativo.  
**Caso relacionado:** CU-21

## 8. Inovação — Central de Notificações Multicanal

### RF-046 — Agendar notificação multicanal
O sistema deverá registrar `Notificacao` para um destinatário `Usuario`, com `titulo`, `mensagem`, `canal` (`EMAIL` ou `PUSH`), `envioPrevisto` e `situacao = AGENDADA`. `enviadaEm` e `motivoFalha` iniciarão nulos. A integração com eventos de Agenda será orquestrada pela camada de Aplicação, sem dependência de Agenda para Inovação.

**Ator:** Administrador, Psicólogo ou Atendente autorizado | **Prioridade:** Alta  
**Origem:** `Notificacao`, `TipoCanal`, `SituacaoNotificacao` e `envioPrevisto`.  
**Dependências:** RF-001; RF-015; destinatário cadastrado.  
**Caso relacionado:** CU-22

### RF-047 — Despachar notificação agendada
O sistema deverá selecionar notificações `AGENDADA` cujo `envioPrevisto` tenha sido atingido e despachá-las pelo contrato `CanalNotificacao`. A camada de Aplicação escolherá a estratégia compatível com `Notificacao.canal`, usando os tipos comportamentais estabilizados `CanalEmail` ou `CanalPush`. A integração com provedores ficará isolada em Serviços Externos por inversão de dependência, sem alterar pacotes nem criar integração de prontuário, financeiro ou teleatendimento.

**Ator:** Sistema por rotina com conta técnica concreta de Administrador ou usuário autorizado | **Prioridade:** Média  
**Origem:** `CanalNotificacao`, `CanalEmail`, `CanalPush` e `Notificacao.canal`.  
**Dependências:** RF-046; canal e configuração de Infraestrutura disponíveis.  
**Caso relacionado:** CU-23

### RF-048 — Registrar envio bem-sucedido
O sistema deverá alterar a notificação para `ENVIADA` e registrar `enviadaEm` quando o canal confirmar o envio, preservando título, mensagem, canal e horário previsto. Não deverá marcar sucesso se o canal falhar ou a confirmação não for obtida.

**Ator:** Sistema como registrador do resultado do canal | **Prioridade:** Alta  
**Origem:** `SituacaoNotificacao.ENVIADA` e `Notificacao.enviadaEm`.  
**Dependências:** RF-047; confirmação do canal.  
**Caso relacionado:** CU-24

### RF-049 — Registrar falha de envio
O sistema deverá alterar a notificação para `FALHA` e registrar `motivoFalha` não vazio quando o despacho não for confirmado, mantendo `enviadaEm = null` e preservando o histórico para nova análise operacional.

**Ator:** Sistema como registrador do resultado do canal | **Prioridade:** Alta  
**Origem:** `SituacaoNotificacao.FALHA` e `Notificacao.motivoFalha`.  
**Dependências:** RF-047; falha ou ausência de confirmação do canal.  
**Caso relacionado:** CU-24

### RF-050 — Consultar situação de notificação
O sistema deverá apresentar a situação atual (`AGENDADA`, `ENVIADA`, `FALHA`), canal, `envioPrevisto`, `enviadaEm` e `motivoFalha` da notificação selecionada, restringindo o acesso ao destinatário e aos usuários autorizados.

**Ator:** Administrador, Psicólogo, Atendente ou Cliente/paciente proprietário | **Prioridade:** Alta  
**Origem:** `Notificacao` e `SituacaoNotificacao`.  
**Dependências:** RF-001; RF-015; RF-046.  
**Caso relacionado:** CU-25

### RF-051 — Consultar histórico de envios
O sistema deverá apresentar o histórico de notificações por período, destinatário, canal e situação, incluindo horários previsto e efetivo e motivos de falha. Cliente/paciente verá somente os próprios registros; Psicólogo e Atendente observarão seu alcance RBAC.

**Ator:** Administrador, Psicólogo, Atendente ou Cliente/paciente | **Prioridade:** Alta  
**Origem:** `Notificacao.envioPrevisto`, `enviadaEm`, `motivoFalha` e `SituacaoNotificacao`.  
**Dependências:** RF-001; RF-015; notificações existentes.  
**Caso relacionado:** CU-25

## 9. Decisões de detalhamento

| Código | Decisão |
|---|---|
| DEC-RF-01 | RFs descrevem ações individuais. Condições de validação e efeitos necessários pertencem ao resultado da mesma ação; cadastros, consultas e alterações são separados. |
| DEC-RF-02 | Contas novas iniciam com `ativo = false`, `bloqueado = true` e motivo padronizado, somente aptas à ativação após especialização concreta completa. O cadastro administrativo de ClientePaciente cria sua especialização Joined e sua situação no enum `SituacaoCadastral`, sem DELETE posterior. Não duplicar vínculo ativo do mesmo par. Cada agendamento possui no máximo um atendimento (`agendamentoId UNIQUE`); concluir RF-044 e marcar RF-041 como `REALIZADO` ocorre na mesma transação. A situação de Atendimento é terminal após `CONCLUIDO` ou `CANCELADO`. |
| DEC-RF-03 | Auditar também mudanças em perfis, permissões, áreas, abordagens, itens de histórico e notificações. Os eventos contêm metadados e não incluem senha, `senhaHash` ou conteúdo profissional indevido. |
| DEC-RF-04 | O catálogo de permissões será definido pela modelagem e administrado por concessão e revogação em perfis. Atendente é uma interface RBAC materializada por `Administrador`, não uma nova especialização de Usuario. Não se cria mecanismo para inventar permissões arbitrárias pelo usuário. |
| DEC-RF-05 | Em RF-017, RF-041 e RF-047 a RF-049, a ação é automática ou realizada por rotina. Rotinas usam uma conta técnica concreta de Administrador com perfil RBAC restrito, cujo UUID preenche `RegistroAuditoria.usuarioId`; não se admite autor nulo ou anônimo. |
| DEC-RF-06 | RF-047 a RF-049 compõem uma única conclusão por `Notificacao.id`: sucesso exige `ENVIADA` com `enviadaEm`; falha exige `FALHA` com `motivoFalha` não vazio e sem `enviadaEm`. Em despachos concorrentes da mesma instância `AGENDADA`, no máximo um resultado terminal é gravado; os demais não alteram esse resultado. As regras de coerência de situação e de transição terminal são validações transacionais complementares às constraints estabilizadas. |

Para sobreposição, consideram-se ativos os agendamentos `PENDENTE` ou `CONFIRMADO`. Reagendar mantém identificador e situação. A confirmação da marcação altera somente `PENDENTE` para `CONFIRMADO`; não cria atendimento nem altera disponibilidade recorrente.

Os dados iniciais de administração e as permissões básicas serão representados em um cenário de configuração inicial. O primeiro acesso não depende da criação de uma conta por usuário ainda não autenticado. Adota-se **cadastro administrativo** para contas de Administrador, Psicólogo, Atendente e Cliente/paciente; não se introduz autocadastro público nesta versão.

## 10. Casos relacionados reservados para detalhamento

| Caso | Nome | Interfaces ou observação de escopo |
|---|---|---|
| CU-01 | Autenticar usuário | Administrador, Psicólogo, Atendente e Cliente/paciente |
| CU-02 | Encerrar sessão | Todas as interfaces |
| CU-03 | Administrar contas de acesso | Administrador; inclui contas de Atendente e ClientePaciente |
| CU-04 | Administrar perfis e permissões | Administrador; configura RBAC de Atendente e demais usuários |
| CU-05 | Autorizar operação protegida | Todas as interfaces, com alcance próprio |
| CU-06 | Consultar painel administrativo | Administrador |
| CU-07 | Consultar auditoria | Administrador |
| CU-08 | Manter perfil profissional | Administrador e Psicólogo; inclui áreas e abordagens |
| CU-09 | Consultar clientes vinculados | Psicólogo |
| CU-10 | Manter cadastro de cliente/paciente | Administrador, Psicólogo vinculado, Atendente autorizado e próprio Cliente/paciente, com escopo restrito |
| CU-11 | Manter vínculos profissionais | Administrador; consultas restritas para Psicólogo, Atendente e Cliente/paciente |
| CU-12 | Manter disponibilidade semanal | Psicólogo; consulta por Administrador e Atendente autorizado |
| CU-13 | Criar agendamento | Administrador, Psicólogo e Atendente autorizado |
| CU-14 | Consultar agenda | Todas as interfaces, com recorte de dados por ator |
| CU-15 | Confirmar agendamento | Administrador, Psicólogo e Atendente autorizado |
| CU-16 | Cancelar agendamento | Administrador, Psicólogo e Atendente autorizado |
| CU-17 | Reagendar horário | Administrador, Psicólogo e Atendente autorizado |
| CU-18 | Registrar atendimento e realização | Psicólogo; agregado único por agendamento |
| CU-19 | Consultar atendimento conceitual | Psicólogo autorizado |
| CU-20 | Manter histórico conceitual de atendimento | Psicólogo; conclusão, cancelamento e novos itens |
| CU-21 | Consultar histórico de atendimentos | Psicólogo autorizado |
| CU-22 | Agendar notificação multicanal | Administrador, Psicólogo e Atendente autorizado |
| CU-23 | Despachar notificação agendada | Rotina do sistema ou usuário autorizado via Strategy |
| CU-24 | Registrar resultado de notificação | Sistema; sucesso com `enviadaEm` ou falha com `motivoFalha` |
| CU-25 | Consultar situação e histórico de notificações | Administrador, Psicólogo, Atendente e Cliente/paciente com alcance próprio |
| CU-26 | Consultar próprios agendamentos do cliente/paciente | Cliente/paciente autenticado |

