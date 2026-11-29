# Auditoria Cruzada e Documentação de Persistência

## Escopo e fontes examinadas

- **UML:** `diagrama_classes_dominio.puml`.
- **DER:** `der_logico.dbml`.
- **DDL consolidado:** `DER_logico_postgresql.sql`.

## Etapa A — Verificação e Auditoria de Consistência

### Checklist técnico

| Verificação | Status | Evidência e resultado |
|---|---|---|
| Cobertura dos sete módulos | APROVADO | Identidade e acesso, Administração, Psicólogos, Clientes/pacientes, Agenda, Atendimento e Inovação possuem representação relacional. |
| Classes persistentes | APROVADO | As 15 classes persistentes do PUML possuem tabelas homônimas, sem omissões. |
| Entidades associativas | APROVADO | UsuarioPerfil, PerfilPermissao, PsicologoAbordagem e PsicologoAreaAtuacao resolvem as quatro associações N:M. Total: 19 tabelas. |
| Atributos e colunas | APROVADO | As 84 colunas correspondem aos atributos persistentes e às FKs técnicas; tipos, caixa dos nomes e nove opcionais foram preservados. |
| Classes comportamentais | APROVADO | CanalNotificacao, CanalEmail e CanalPush não geraram tabelas nem FK polimórfica. Somente `Notificacao.canal` persiste a escolha do canal. |
| Herança Joined | APROVADO | Administrador, Psicologo e ClientePaciente possuem `id` como PK e FK para Usuario, formando três relações 1:1 por PK compartilhada. |
| N:M e duplicidade | APROVADO | As quatro associativas possuem PK composta pelas duas FKs, impedindo a repetição do mesmo par. |
| Relações 1:N | APROVADO | As FKs estão no lado N e são NOT NULL quando a multiplicidade do lado 1 é obrigatória. |
| Agendamento–Atendimento | APROVADO | `Atendimento.agendamentoId` é NOT NULL e UNIQUE: todo atendimento tem um agendamento e cada agendamento tem no máximo um atendimento. |
| Participantes do atendimento | APROVADO | Não há FKs redundantes de Atendimento para Psicologo ou ClientePaciente; os participantes são derivados pelo Agendamento. |
| Mínimos UML `1..*` | RESSALVA | FKs não garantem pelo menos um Perfil por Usuario, uma Permissao por Perfil, uma AreaAtuacao por Psicologo ou um ItemHistorico por Atendimento. Exigem transação de criação, validação diferida ou trigger. |
| Abstração e cobertura da herança | RESSALVA | O banco admite Usuario sem subclasse e não impede múltiplas especializações para o mesmo id. O PUML não declara disjunção; a abstração/cobertura desejada deve ser garantida pela aplicação. |
| Ações das 20 FKs | APROVADO | O DDL consolidado utiliza `ON DELETE RESTRICT ON UPDATE RESTRICT` nas 20 FKs. |
| Senha | APROVADO ESTRUTURAL | Existe apenas `Usuario.senhaHash varchar(255) NOT NULL`; nenhuma coluna representa senha em texto puro. O algoritmo e a comparação segura pertencem à infraestrutura. |
| ItemHistorico conceitual | RESSALVA ÉTICA | Há nota explícita proibindo dados clínicos reais. Um tipo TEXT/CHECK não diferencia conteúdo conceitual de dado real; a restrição exige validação, governança e revisão de conteúdo na aplicação. |
| Consolidação do DDL em PostgreSQL | APROVADO | A especificação definitiva utiliza integralmente a sintaxe PostgreSQL, com identificadores delimitados, tipos nomeados e constraints preservadas. |
| ENUMs PostgreSQL | APROVADO | Os sete tipos nomeados são criados antes das tabelas e referenciados nas sete colunas correspondentes. |
| Identificadores e CHECKs | APROVADO | Aspas duplas preservam a caixa dos identificadores, inclusive dentro das cinco expressões CHECK. |
| Comentários | APROVADO | A documentação do esquema utiliza `COMMENT ON TABLE` e `COMMENT ON COLUMN`. |
| Integridade do DDL consolidado | APROVADO | 7 CREATE TYPE, 19 CREATE TABLE, 84 colunas, 20 FKs, 20 pares RESTRICT, oito UNIQUE e cinco CHECK foram confirmados. |
| Validação PostgreSQL | APROVADO ESTÁTICO | Os 57 comandos foram aceitos pelo parser `pglast/libpg_query`; recomenda-se execução de integração antes do deploy. |

### Especificação consolidada do Script DDL

O script `DER_logico_postgresql.sql` constitui a especificação definitiva do banco em PostgreSQL. A consolidação compreende:

1. Criação dos sete ENUMs nomeados do DBML antes das tabelas.
2. Delimitação dos identificadores por aspas duplas, preservando os nomes camelCase.
3. Referência aos tipos ENUM nomeados nas colunas correspondentes.
4. Documentação do esquema com `COMMENT ON TABLE` e `COMMENT ON COLUMN`.
5. Delimitação dos identificadores dentro das expressões CHECK.
6. Manutenção de todas as chaves, unicidades, CHECKs e ações RESTRICT.
7. Verificação imediata das FKs, sem cláusulas `DEFERRABLE`, em conformidade com a política de integridade adotada.

**Limite da política de exclusão:** `ON DELETE RESTRICT` impede excluir um registro-pai referenciado, mas não proíbe sozinho todo `DELETE` em registros históricos ou filhos. A proibição geral deve ser complementada por permissões, serviços e, quando necessário, triggers.

## Etapa B — Dicionário de Dados Completo

Convenções: **NN** significa NOT NULL; “Associação” na origem identifica uma coluna técnica de relacionamento. Os CHECKs são citados pelo nome definido no DDL.

### Módulo Identidade e acesso

#### Tabela Usuario

| Coluna | Tipo | Obrigatório (NOT NULL) | Chave / Restrições (PK, FK, UNIQUE, CHECK) | Domínio e Regras de Negócio | Origem (Classe.atributo ou Associação) |
|---|---|---|---|---|---|
| id | uuid | Sim | PK | Identificador único compartilhado com as subclasses Joined. | Usuario.id |
| nome | varchar(150) | Sim | — | Nome do usuário, até 150 caracteres. | Usuario.nome |
| email | varchar(254) | Sim | UNIQUE | E-mail único para identidade e contato. | Usuario.email |
| cpf | char(11) | Sim | UNIQUE | CPF único, somente 11 dígitos em formato canônico. | Usuario.cpf |
| senhaHash | varchar(255) | Sim | — | Somente hash criptográfico; senha em texto puro é proibida. | Usuario.senhaHash |
| ativo | boolean | Sim | — | Controla ativação lógica da conta em substituição à exclusão. | Usuario.ativo |
| bloqueado | boolean | Sim | — | Indica bloqueio de acesso, independentemente da ativação. | Usuario.bloqueado |
| motivoBloqueio | varchar(500) | Não | — | Justificativa opcional do bloqueio. | Usuario.motivoBloqueio |
| criadoEm | timestamptz | Sim | — | Data e hora de criação com fuso horário. | Usuario.criadoEm |

#### Tabela Perfil

| Coluna | Tipo | Obrigatório (NOT NULL) | Chave / Restrições (PK, FK, UNIQUE, CHECK) | Domínio e Regras de Negócio | Origem (Classe.atributo ou Associação) |
|---|---|---|---|---|---|
| id | uuid | Sim | PK | Identificador do perfil. | Perfil.id |
| nome | varchar(100) | Sim | UNIQUE | Nome único do perfil, evitando duplicação de catálogo. | Perfil.nome |
| descricao | text | Sim | — | Descrição das responsabilidades do perfil. | Perfil.descricao |

#### Tabela Permissao

| Coluna | Tipo | Obrigatório (NOT NULL) | Chave / Restrições (PK, FK, UNIQUE, CHECK) | Domínio e Regras de Negócio | Origem (Classe.atributo ou Associação) |
|---|---|---|---|---|---|
| id | uuid | Sim | PK | Identificador da permissão. | Permissao.id |
| acao | varchar(100) | Sim | UNIQUE | Ação autorizável única, evitando permissões duplicadas. | Permissao.acao |
| descricao | text | Sim | — | Descrição do alcance da permissão. | Permissao.descricao |

#### Tabela UsuarioPerfil

| Coluna | Tipo | Obrigatório (NOT NULL) | Chave / Restrições (PK, FK, UNIQUE, CHECK) | Domínio e Regras de Negócio | Origem (Classe.atributo ou Associação) |
|---|---|---|---|---|---|
| usuarioId | uuid | Sim | PK composta; FK → Usuario.id; DELETE/UPDATE RESTRICT | Parte do par único usuário–perfil; cada Usuario pode ter 1..* Perfis. | Associação Usuario–Perfil |
| perfilId | uuid | Sim | PK composta; FK → Perfil.id; DELETE/UPDATE RESTRICT | Parte do par único; cada Perfil pode agrupar 0..* Usuarios. | Associação Usuario–Perfil |

#### Tabela PerfilPermissao

| Coluna | Tipo | Obrigatório (NOT NULL) | Chave / Restrições (PK, FK, UNIQUE, CHECK) | Domínio e Regras de Negócio | Origem (Classe.atributo ou Associação) |
|---|---|---|---|---|---|
| perfilId | uuid | Sim | PK composta; FK → Perfil.id; DELETE/UPDATE RESTRICT | Parte do par único; cada Perfil pode reunir 1..* Permissoes. | Associação Perfil–Permissao |
| permissaoId | uuid | Sim | PK composta; FK → Permissao.id; DELETE/UPDATE RESTRICT | Parte do par único; cada Permissao pode integrar 0..* Perfis. | Associação Perfil–Permissao |

### Módulo Administração

#### Tabela Administrador

| Coluna | Tipo | Obrigatório (NOT NULL) | Chave / Restrições (PK, FK, UNIQUE, CHECK) | Domínio e Regras de Negócio | Origem (Classe.atributo ou Associação) |
|---|---|---|---|---|---|
| id | uuid | Sim | PK; FK → Usuario.id; DELETE/UPDATE RESTRICT | PK compartilhada da herança Joined; relação 1:1 com Usuario. | Usuario.id (herdado por Administrador) |
| cargo | varchar(100) | Sim | — | Cargo administrativo do especialista em Usuario. | Administrador.cargo |

#### Tabela RegistroAuditoria

| Coluna | Tipo | Obrigatório (NOT NULL) | Chave / Restrições (PK, FK, UNIQUE, CHECK) | Domínio e Regras de Negócio | Origem (Classe.atributo ou Associação) |
|---|---|---|---|---|---|
| id | uuid | Sim | PK | Identificador do evento de auditoria. | RegistroAuditoria.id |
| dataHora | timestamptz | Sim | — | Instante do evento administrativo com fuso horário. | RegistroAuditoria.dataHora |
| acao | varchar(100) | Sim | — | Ação administrativa registrada; não possui UNIQUE por se repetir no histórico. | RegistroAuditoria.acao |
| recurso | varchar(150) | Sim | — | Recurso afetado pela ação. | RegistroAuditoria.recurso |
| detalhes | text | Sim | — | Detalhes textuais do evento, sem exclusão física do histórico. | RegistroAuditoria.detalhes |
| usuarioId | uuid | Sim | FK → Usuario.id; DELETE/UPDATE RESTRICT | Autor obrigatório; um Usuario possui 0..* registros. | Associação RegistroAuditoria–Usuario |

### Módulo Psicólogos

#### Tabela Psicologo

| Coluna | Tipo | Obrigatório (NOT NULL) | Chave / Restrições (PK, FK, UNIQUE, CHECK) | Domínio e Regras de Negócio | Origem (Classe.atributo ou Associação) |
|---|---|---|---|---|---|
| id | uuid | Sim | PK; FK → Usuario.id; DELETE/UPDATE RESTRICT | PK compartilhada da herança Joined; relação 1:1 com Usuario. | Usuario.id (herdado por Psicologo) |
| crp | varchar(20) | Sim | UNIQUE | Registro profissional único no Conselho Regional de Psicologia. | Psicologo.crp |

#### Tabela Abordagem

| Coluna | Tipo | Obrigatório (NOT NULL) | Chave / Restrições (PK, FK, UNIQUE, CHECK) | Domínio e Regras de Negócio | Origem (Classe.atributo ou Associação) |
|---|---|---|---|---|---|
| id | uuid | Sim | PK | Identificador da abordagem. | Abordagem.id |
| nome | varchar(150) | Sim | UNIQUE | Nome único da abordagem profissional. | Abordagem.nome |
| descricao | text | Sim | — | Descrição da abordagem, independentemente dos profissionais vinculados. | Abordagem.descricao |

#### Tabela AreaAtuacao

| Coluna | Tipo | Obrigatório (NOT NULL) | Chave / Restrições (PK, FK, UNIQUE, CHECK) | Domínio e Regras de Negócio | Origem (Classe.atributo ou Associação) |
|---|---|---|---|---|---|
| id | uuid | Sim | PK | Identificador da área de atuação. | AreaAtuacao.id |
| nome | varchar(150) | Sim | UNIQUE | Nome único da área de atuação. | AreaAtuacao.nome |
| descricao | text | Sim | — | Descrição da área, sem repetir grupos de profissionais. | AreaAtuacao.descricao |

#### Tabela PsicologoAbordagem

| Coluna | Tipo | Obrigatório (NOT NULL) | Chave / Restrições (PK, FK, UNIQUE, CHECK) | Domínio e Regras de Negócio | Origem (Classe.atributo ou Associação) |
|---|---|---|---|---|---|
| psicologoId | uuid | Sim | PK composta; FK → Psicologo.id; DELETE/UPDATE RESTRICT | Parte do par único; Psicologo adota 0..* Abordagens. | Associação Psicologo–Abordagem |
| abordagemId | uuid | Sim | PK composta; FK → Abordagem.id; DELETE/UPDATE RESTRICT | Parte do par único; Abordagem pode ser adotada por 0..* Psicologos. | Associação Psicologo–Abordagem |

#### Tabela PsicologoAreaAtuacao

| Coluna | Tipo | Obrigatório (NOT NULL) | Chave / Restrições (PK, FK, UNIQUE, CHECK) | Domínio e Regras de Negócio | Origem (Classe.atributo ou Associação) |
|---|---|---|---|---|---|
| psicologoId | uuid | Sim | PK composta; FK → Psicologo.id; DELETE/UPDATE RESTRICT | Parte do par único; Psicologo atua em 1..* áreas, cujo mínimo exige regra transacional. | Associação Psicologo–AreaAtuacao |
| areaAtuacaoId | uuid | Sim | PK composta; FK → AreaAtuacao.id; DELETE/UPDATE RESTRICT | Parte do par único; cada área reúne 0..* Psicologos. | Associação Psicologo–AreaAtuacao |

### Módulo Clientes/pacientes

#### Tabela ClientePaciente

| Coluna | Tipo | Obrigatório (NOT NULL) | Chave / Restrições (PK, FK, UNIQUE, CHECK) | Domínio e Regras de Negócio | Origem (Classe.atributo ou Associação) |
|---|---|---|---|---|---|
| id | uuid | Sim | PK; FK → Usuario.id; DELETE/UPDATE RESTRICT | PK compartilhada da herança Joined; relação 1:1 com Usuario. | Usuario.id (herdado por ClientePaciente) |
| dataNascimento | date | Não | — | Data administrativa opcional de nascimento. | ClientePaciente.dataNascimento |
| telefone | varchar(30) | Não | — | Contato administrativo opcional. | ClientePaciente.telefone |
| situacao | SituacaoCadastral | Sim | ENUM | PENDENTE, ATIVO ou INATIVO; situação cadastral distinta do acesso em Usuario. | ClientePaciente.situacao |

#### Tabela VinculoProfissional

| Coluna | Tipo | Obrigatório (NOT NULL) | Chave / Restrições (PK, FK, UNIQUE, CHECK) | Domínio e Regras de Negócio | Origem (Classe.atributo ou Associação) |
|---|---|---|---|---|---|
| id | uuid | Sim | PK | Identidade própria da classe associativa temporal. | VinculoProfissional.id |
| dataInicio | date | Sim | — | Início obrigatório da vigência do vínculo. | VinculoProfissional.dataInicio |
| dataFim | date | Não | — | Encerramento opcional; permite preservar vínculos históricos. | VinculoProfissional.dataFim |
| ativo | boolean | Sim | — | Indicador de vigência lógica, usado em vez de excluir o vínculo. | VinculoProfissional.ativo |
| clientePacienteId | uuid | Sim | FK → ClientePaciente.id; DELETE/UPDATE RESTRICT | Cliente obrigatório; ClientePaciente possui 0..* vínculos. | Associação ClientePaciente–VinculoProfissional |
| psicologoId | uuid | Sim | FK → Psicologo.id; DELETE/UPDATE RESTRICT | Profissional obrigatório; Psicologo possui 0..* vínculos. | Associação VinculoProfissional–Psicologo |

### Módulo Agenda

#### Tabela Disponibilidade

| Coluna | Tipo | Obrigatório (NOT NULL) | Chave / Restrições (PK, FK, UNIQUE, CHECK) | Domínio e Regras de Negócio | Origem (Classe.atributo ou Associação) |
|---|---|---|---|---|---|
| id | uuid | Sim | PK | Identificador da disponibilidade semanal. | Disponibilidade.id |
| diaSemana | DiaSemana | Sim | ENUM | SEGUNDA, TERCA, QUARTA, QUINTA, SEXTA, SABADO ou DOMINGO. | Disponibilidade.diaSemana |
| horaInicio | time | Sim | CHECK chk_disponibilidade_horario | Início do intervalo; deve ser anterior a horaFim. | Disponibilidade.horaInicio |
| horaFim | time | Sim | CHECK chk_disponibilidade_horario | Fim do intervalo; `horaFim > horaInicio`. | Disponibilidade.horaFim |
| ativa | boolean | Sim | — | Ativação lógica do intervalo, sem apagar seu histórico. | Disponibilidade.ativa |
| psicologoId | uuid | Sim | FK → Psicologo.id; DELETE/UPDATE RESTRICT | Profissional obrigatório; composição com 0..* disponibilidades por Psicologo. | Associação Psicologo–Disponibilidade |

#### Tabela Agendamento

| Coluna | Tipo | Obrigatório (NOT NULL) | Chave / Restrições (PK, FK, UNIQUE, CHECK) | Domínio e Regras de Negócio | Origem (Classe.atributo ou Associação) |
|---|---|---|---|---|---|
| id | uuid | Sim | PK | Identificador do agendamento. | Agendamento.id |
| inicio | timestamptz | Sim | CHECK chk_agendamento_periodo | Início do compromisso; deve ser anterior a fim. | Agendamento.inicio |
| fim | timestamptz | Sim | CHECK chk_agendamento_periodo | Fim do compromisso; `fim > inicio`. | Agendamento.fim |
| estado | EstadoAgendamento | Sim | ENUM; CHECK chk_agendamento_motivo_cancelamento | PENDENTE, CONFIRMADO, CANCELADO ou REALIZADO; cancelamento exige motivo. | Agendamento.estado |
| motivoCancelamento | varchar(500) | Não | CHECK chk_agendamento_motivo_cancelamento | Obrigatório e não vazio quando estado=CANCELADO; permitido nulo nos demais estados. | Agendamento.motivoCancelamento |
| criadoEm | timestamptz | Sim | — | Instante de criação do registro. | Agendamento.criadoEm |
| psicologoId | uuid | Sim | FK → Psicologo.id; DELETE/UPDATE RESTRICT | Profissional obrigatório; conflitos entre horários exigem controle transacional. | Associação Agendamento–Psicologo |
| clientePacienteId | uuid | Sim | FK → ClientePaciente.id; DELETE/UPDATE RESTRICT | Cliente obrigatório; conflitos entre horários exigem controle transacional. | Associação Agendamento–ClientePaciente |

### Módulo Atendimento

#### Tabela Atendimento

| Coluna | Tipo | Obrigatório (NOT NULL) | Chave / Restrições (PK, FK, UNIQUE, CHECK) | Domínio e Regras de Negócio | Origem (Classe.atributo ou Associação) |
|---|---|---|---|---|---|
| id | uuid | Sim | PK | Identificador do atendimento. | Atendimento.id |
| inicio | timestamptz | Sim | — | Instante de início do atendimento. | Atendimento.inicio |
| duracaoMinutos | int | Não | CHECK chk_atendimento_duracao_positiva | Quando informada, duração deve ser maior que zero. | Atendimento.duracaoMinutos |
| tipo | TipoAtendimento | Sim | ENUM | PRESENCIAL ou REMOTO. | Atendimento.tipo |
| situacao | SituacaoAtendimento | Sim | ENUM; CHECK chk_atendimento_motivo_cancelamento | EM_ANDAMENTO, CONCLUIDO ou CANCELADO; cancelamento exige motivo. | Atendimento.situacao |
| motivoCancelamento | varchar(500) | Não | CHECK chk_atendimento_motivo_cancelamento | Obrigatório e não vazio quando situacao=CANCELADO; permitido nulo nos demais estados. | Atendimento.motivoCancelamento |
| agendamentoId | uuid | Sim | FK → Agendamento.id; UNIQUE; DELETE/UPDATE RESTRICT | Todo atendimento possui um agendamento; cada agendamento possui 0..1 atendimento. | Associação Atendimento–Agendamento |

#### Tabela ItemHistorico

| Coluna | Tipo | Obrigatório (NOT NULL) | Chave / Restrições (PK, FK, UNIQUE, CHECK) | Domínio e Regras de Negócio | Origem (Classe.atributo ou Associação) |
|---|---|---|---|---|---|
| id | uuid | Sim | PK | Identificador do item histórico. | ItemHistorico.id |
| dataHora | timestamptz | Sim | — | Instante do evento histórico. | ItemHistorico.dataHora |
| evento | varchar(100) | Sim | — | Tipo ou título do evento conceitual. | ItemHistorico.evento |
| descricaoConceitual | text | Sim | — | Conteúdo exclusivamente conceitual/fictício; dados clínicos reais são proibidos por política de aplicação. | ItemHistorico.descricaoConceitual |
| atendimentoId | uuid | Sim | FK → Atendimento.id; DELETE/UPDATE RESTRICT | Atendimento obrigatório; composição exige 1..* itens, mínimo garantido por transação. | Associação Atendimento–ItemHistorico |

### Módulo Inovação — Central de Notificações Multicanal

#### Tabela Notificacao

| Coluna | Tipo | Obrigatório (NOT NULL) | Chave / Restrições (PK, FK, UNIQUE, CHECK) | Domínio e Regras de Negócio | Origem (Classe.atributo ou Associação) |
|---|---|---|---|---|---|
| id | uuid | Sim | PK | Identificador da notificação. | Notificacao.id |
| titulo | varchar(150) | Sim | — | Título da comunicação. | Notificacao.titulo |
| mensagem | text | Sim | — | Corpo da comunicação, sem dependência do canal concreto. | Notificacao.mensagem |
| canal | TipoCanal | Sim | ENUM | EMAIL ou PUSH; CanalNotificacao/Email/Push não são persistidos. | Notificacao.canal |
| situacao | SituacaoNotificacao | Sim | ENUM | AGENDADA, ENVIADA ou FALHA. | Notificacao.situacao |
| envioPrevisto | timestamptz | Sim | — | Instante planejado para o envio. | Notificacao.envioPrevisto |
| enviadaEm | timestamptz | Não | — | Instante efetivo do envio, quando disponível. | Notificacao.enviadaEm |
| motivoFalha | varchar(500) | Não | — | Motivo opcional registrado para falha de envio. | Notificacao.motivoFalha |
| usuarioId | uuid | Sim | FK → Usuario.id; DELETE/UPDATE RESTRICT | Destinatário obrigatório; qualquer especialização de Usuario pode ser notificada. | Associação Notificacao–Usuario |

## Etapa C — Mapeamento Objeto-Relacional e Justificativas para o Dossiê

### Tabela de Mapeamento Objeto-Relacional

| Módulo | Classe de Domínio | Tabela Relacional | Estratégia Aplicada |
|---|---|---|---|
| Identidade e acesso | Usuario | Usuario | Mapeamento direto da superclasse abstrata da hierarquia Joined |
| Identidade e acesso | Perfil | Perfil | Mapeamento direto |
| Identidade e acesso | Permissao | Permissao | Mapeamento direto |
| Identidade e acesso | Associação Usuario–Perfil | UsuarioPerfil | Associativa N:M com PK composta |
| Identidade e acesso | Associação Perfil–Permissao | PerfilPermissao | Associativa N:M com PK composta |
| Administração | Administrador | Administrador | Herança Joined com PK/FK compartilhada |
| Administração | RegistroAuditoria | RegistroAuditoria | Mapeamento direto e FK para o autor Usuario |
| Psicólogos | Psicologo | Psicologo | Herança Joined com PK/FK compartilhada |
| Psicólogos | Abordagem | Abordagem | Mapeamento direto |
| Psicólogos | AreaAtuacao | AreaAtuacao | Mapeamento direto |
| Psicólogos | Associação Psicologo–Abordagem | PsicologoAbordagem | Associativa N:M com PK composta |
| Psicólogos | Associação Psicologo–AreaAtuacao | PsicologoAreaAtuacao | Associativa N:M com PK composta |
| Clientes/pacientes | ClientePaciente | ClientePaciente | Herança Joined com PK/FK compartilhada |
| Clientes/pacientes | VinculoProfissional | VinculoProfissional | Mapeamento direto de classe associativa temporal |
| Agenda | Disponibilidade | Disponibilidade | Mapeamento direto da composição 1:N |
| Agenda | Agendamento | Agendamento | Mapeamento direto com duas FKs obrigatórias |
| Atendimento | Atendimento | Atendimento | Mapeamento direto com FK UNIQUE para relação 1:0..1 |
| Atendimento | ItemHistorico | ItemHistorico | Mapeamento direto da composição 1:N |
| Inovação | Notificacao | Notificacao | Mapeamento direto com FK para Usuario |

CanalNotificacao, CanalEmail e CanalPush não aparecem no mapeamento por serem elementos de comportamento/polimorfismo, e não entidades persistentes.

### Normalização até a Terceira Forma Normal

O modelo atende à **1FN** porque todas as colunas possuem valores atômicos e os grupos repetitivos foram separados em entidades próprias. Atende à **2FN** porque os atributos não chave dependem da totalidade da chave: nas quatro associativas, a PK composta contém somente as duas FKs necessárias ao par; nas demais tabelas, cada atributo depende da PK simples. Atende à **3FN** porque não foram identificadas dependências transitivas entre atributos não chave. Em particular, Atendimento referencia apenas Agendamento e não repete psicologoId ou clientePacienteId, que já são determinados pelo agendamento. Catálogos, vínculos, eventos e associações permanecem separados, evitando redundância e anomalias de inserção, atualização e manutenção do histórico.

### Estratégia Tabela por Subclasse (Joined)

A hierarquia foi mapeada pela estratégia **Tabela por Subclasse (Joined)**. Usuario concentra os atributos comuns e as regras de identidade e acesso, enquanto Administrador, Psicologo e ClientePaciente armazenam apenas seus atributos especializados. Em cada subclasse, `id` é simultaneamente PK e FK para `Usuario.id`, implementando PK compartilhada e cardinalidade 1:1. A alternativa evita uma tabela única com colunas especializadas nulas e também evita repetir os dados comuns em tabelas independentes. Como FKs não impõem abstração, cobertura ou disjunção entre subclasses, essas regras devem ser explicitadas e garantidas pela camada de negócio conforme o conjunto de generalização pretendido.

### Associações N:M e VinculoProfissional

As associações Usuario–Perfil, Perfil–Permissao, Psicologo–Abordagem e Psicologo–AreaAtuacao foram decompostas em tabelas associativas. Cada uma possui PK composta pelas duas FKs, o que elimina pares duplicados e preserva a atomicidade exigida pela normalização. **VinculoProfissional** não foi reduzido a uma junção pura: por possuir `id`, `dataInicio`, `dataFim` e `ativo`, permanece uma classe associativa temporal com identidade e ciclo de vida próprios. Suas FKs obrigatórias para ClientePaciente e Psicologo resolvem o vínculo N:M temporal sem perder seu histórico.

### Integridade Referencial e Inativação Lógica

As 20 FKs utilizam `ON DELETE RESTRICT` e `ON UPDATE RESTRICT`, preservando referências e a estabilidade dos identificadores. A remoção de um registro-pai referenciado é bloqueada, evitando perda cascata de informações. A política de histórico é complementada por `Usuario.ativo/bloqueado`, `ClientePaciente.situacao`, `VinculoProfissional.ativo`, `Disponibilidade.ativa` e pelos estados de Agendamento, Atendimento e Notificacao. Assim, encerramento, cancelamento e inativação substituem o DELETE físico.

RESTRICT não constitui uma proibição universal de exclusão: registros filhos ou não referenciados ainda podem ser apagados por comandos diretos. Por isso, a política deve ser completada com permissões de banco, serviços transacionais e triggers quando exigida. RegistroAuditoria e ItemHistorico devem ser tratados como históricos de apenas acréscimo.

### Regras complementares de implementação

Os mínimos `1..*` que não podem ser garantidos por FK devem usar criação transacional do agregado, constraints diferidas ou triggers. A ausência de sobreposição de Agendamento exige controle transacional com bloqueio adequado ou constraint de exclusão temporal, pois envolve múltiplas linhas. A exigência de conteúdo apenas conceitual em ItemHistorico é uma política semântica de privacidade e não pode ser comprovada por CHECK; deve ser aplicada pela aplicação e pela governança de dados.

