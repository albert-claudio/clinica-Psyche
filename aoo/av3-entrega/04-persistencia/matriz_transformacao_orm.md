# Matriz de Transformação Objeto-Relacional

**Convenções:** a caixa camelCase dos identificadores é preservada. Todas as FKs usam `ON DELETE RESTRICT ON UPDATE RESTRICT`. Nas colunas técnicas de associação, o Tipo OO indica a classe referenciada pelo extremo UML; sua representação relacional é o identificador `uuid`. NULL corresponde ao atributo UML `[0..1]`.

## Tabela 1 — Matriz Estrutural (Classes, Heranças, Associações e Enums para Tabelas)

| Módulo | Elemento no Domínio (UML) | Tipo UML | Tabela / Estrutura Relacional | Estratégia de Transformação Aplicada |
|---|---|---|---|---|
| Identidade e acesso | Usuario | Classe abstrata persistente | Usuario | Superclasse da estratégia Joined; contém os nove atributos comuns. |
| Identidade e acesso | Perfil | Classe persistente | Perfil | Mapeamento direto classe–tabela e atributo–coluna. |
| Identidade e acesso | Permissao | Classe persistente | Permissao | Mapeamento direto classe–tabela e atributo–coluna. |
| Administração | Administrador | Classe persistente especializada | Administrador | Subclasse Joined; armazena apenas `cargo` e compartilha `id` com Usuario. |
| Administração | RegistroAuditoria | Classe persistente | RegistroAuditoria | Mapeamento direto; autor representado pela FK técnica `usuarioId`. |
| Psicólogos | Psicologo | Classe persistente especializada | Psicologo | Subclasse Joined; armazena apenas `crp` e compartilha `id` com Usuario. |
| Psicólogos | Abordagem | Classe persistente | Abordagem | Mapeamento direto; catálogo independente agregado por Psicologo. |
| Psicólogos | AreaAtuacao | Classe persistente | AreaAtuacao | Mapeamento direto; catálogo independente agregado por Psicologo. |
| Clientes/pacientes | ClientePaciente | Classe persistente especializada | ClientePaciente | Subclasse Joined; três atributos próprios e `id` compartilhado com Usuario. |
| Clientes/pacientes | VinculoProfissional | Classe associativa temporal | VinculoProfissional | PK própria, atributos temporais e duas FKs para os extremos da associação. |
| Agenda | Disponibilidade | Classe persistente | Disponibilidade | Mapeamento direto da parte da composição; FK obrigatória para Psicologo. |
| Agenda | Agendamento | Classe persistente | Agendamento | Mapeamento direto; duas FKs obrigatórias para os participantes. |
| Atendimento | Atendimento | Classe persistente | Atendimento | Mapeamento direto; `agendamentoId` NOT NULL UNIQUE implementa 0..1:1. |
| Atendimento | ItemHistorico | Classe persistente | ItemHistorico | Mapeamento direto da parte da composição; FK para Atendimento. |
| Inovação | Notificacao | Classe persistente | Notificacao | Mapeamento direto; destinatário representado por `usuarioId`. |
| Administração | Administrador --\|> Usuario | Generalização | Usuario.id - Administrador.id | Herança Joined: `Administrador.id` é PK e FK 1:1 para `Usuario.id`. |
| Psicólogos | Psicologo --\|> Usuario | Generalização | Usuario.id - Psicologo.id | Herança Joined: `Psicologo.id` é PK e FK 1:1 para `Usuario.id`. |
| Clientes/pacientes | ClientePaciente --\|> Usuario | Generalização | Usuario.id - ClientePaciente.id | Herança Joined: `ClientePaciente.id` é PK e FK 1:1 para `Usuario.id`. |
| Identidade e acesso | Usuario "0..\*" o-- "1..\*" Perfil | Agregação N:M | UsuarioPerfil | Decomposição em PK composta `(usuarioId, perfilId)` e duas FKs; o mínimo 1..\* exige regra transacional. |
| Identidade e acesso | Perfil "0..\*" o-- "1..\*" Permissao | Agregação N:M | PerfilPermissao | Decomposição em PK composta `(perfilId, permissaoId)` e duas FKs; o mínimo 1..\* exige regra transacional. |
| Administração | RegistroAuditoria "0..\*" --> "1" Usuario | Associação 1:N | RegistroAuditoria.usuarioId | FK NOT NULL no lado N; cada registro tem um autor e Usuario pode ter 0..\* registros. |
| Psicólogos | Psicologo "0..\*" o-- "0..\*" Abordagem | Agregação N:M | PsicologoAbordagem | Decomposição em PK composta `(psicologoId, abordagemId)` e duas FKs. |
| Psicólogos | Psicologo "0..\*" o-- "1..\*" AreaAtuacao | Agregação N:M | PsicologoAreaAtuacao | Decomposição em PK composta `(psicologoId, areaAtuacaoId)`; o mínimo 1..\* exige regra transacional. |
| Clientes/pacientes | ClientePaciente "1" \*-- "0..\*" VinculoProfissional | Composição 1:N | VinculoProfissional.clientePacienteId | FK NOT NULL no lado N; o vínculo não existe sem seu ClientePaciente. |
| Clientes/pacientes | VinculoProfissional "0..\*" --> "1" Psicologo | Associação 1:N | VinculoProfissional.psicologoId | Segunda FK NOT NULL da classe associativa temporal. |
| Agenda | Disponibilidade "0..\*" --\* "1" Psicologo | Composição 1:N | Disponibilidade.psicologoId | FK NOT NULL; cada disponibilidade pertence a um Psicologo. |
| Agenda | Agendamento "0..\*" --> "1" Psicologo | Associação 1:N | Agendamento.psicologoId | FK NOT NULL para o profissional do agendamento. |
| Agenda | Agendamento "0..\*" --> "1" ClientePaciente | Associação 1:N | Agendamento.clientePacienteId | FK NOT NULL para o cliente do agendamento. |
| Atendimento | Atendimento "0..1" --> "1" Agendamento | Associação 0..1:1 | Atendimento.agendamentoId | FK NOT NULL UNIQUE; garante um agendamento por atendimento e no máximo um atendimento por agendamento. |
| Atendimento | Atendimento "1" \*-- "1..\*" ItemHistorico | Composição 1:N | ItemHistorico.atendimentoId | FK NOT NULL no item; a existência mínima de um item por atendimento exige transação. |
| Atendimento | Atendimento ..> Psicologo e ClientePaciente | Dependências derivadas | Agendamento.psicologoId e Agendamento.clientePacienteId | Navegação obtida pelo Agendamento; nenhuma FK adicional em Atendimento, evitando redundância. |
| Inovação | Notificacao "0..\*" --> "1" Usuario | Associação 1:N | Notificacao.usuarioId | FK NOT NULL; qualquer especialização de Usuario pode ser destinatária. |
| Inovação | Notificacao ..> CanalNotificacao | Dependência de Strategy | Notificacao.canal | Persiste somente o enum do canal; o contrato comportamental não gera FK ou tabela. |
| Clientes/pacientes | SituacaoCadastral | Enum | CREATE TYPE SituacaoCadastral AS ENUM | Valores: PENDENTE, ATIVO, INATIVO; usado em ClientePaciente.situacao. |
| Agenda | DiaSemana | Enum | CREATE TYPE DiaSemana AS ENUM | Valores: SEGUNDA, TERCA, QUARTA, QUINTA, SEXTA, SABADO, DOMINGO; usado em Disponibilidade.diaSemana. |
| Agenda | EstadoAgendamento | Enum | CREATE TYPE EstadoAgendamento AS ENUM | Valores: PENDENTE, CONFIRMADO, CANCELADO, REALIZADO; usado em Agendamento.estado. |
| Atendimento | TipoAtendimento | Enum | CREATE TYPE TipoAtendimento AS ENUM | Valores: PRESENCIAL, REMOTO; usado em Atendimento.tipo. |
| Atendimento | SituacaoAtendimento | Enum | CREATE TYPE SituacaoAtendimento AS ENUM | Valores: EM_ANDAMENTO, CONCLUIDO, CANCELADO; usado em Atendimento.situacao. |
| Inovação | TipoCanal | Enum | CREATE TYPE TipoCanal AS ENUM | Valores: EMAIL, PUSH; usado em Notificacao.canal. |
| Inovação | SituacaoNotificacao | Enum | CREATE TYPE SituacaoNotificacao AS ENUM | Valores: AGENDADA, ENVIADA, FALHA; usado em Notificacao.situacao. |

## Tabela 2 — Matriz Detalhada (Atributo / Associação para Coluna)

### Módulo Identidade e acesso

| Classe / Associação (OO) | Atributo / Papel (OO) | Tipo OO | Tabela Relacional | Coluna Relacional | Tipo SQL | Papel / Restrição (PK, FK, UNIQUE, CHECK, NULL/NOT NULL) |
|---|---|---|---|---|---|---|
| Usuario | id | UUID | Usuario | id | uuid | PK; NOT NULL |
| Usuario | nome | String | Usuario | nome | varchar(150) | NOT NULL |
| Usuario | email | String | Usuario | email | varchar(254) | UNIQUE; NOT NULL |
| Usuario | cpf | String | Usuario | cpf | char(11) | UNIQUE; NOT NULL; 11 dígitos canônicos |
| Usuario | senhaHash | String | Usuario | senhaHash | varchar(255) | NOT NULL; somente hash |
| Usuario | ativo | Boolean | Usuario | ativo | boolean | NOT NULL; inativação lógica |
| Usuario | bloqueado | Boolean | Usuario | bloqueado | boolean | NOT NULL |
| Usuario | motivoBloqueio | String [0..1] | Usuario | motivoBloqueio | varchar(500) | NULL |
| Usuario | criadoEm | DateTime | Usuario | criadoEm | timestamptz | NOT NULL |
| Perfil | id | UUID | Perfil | id | uuid | PK; NOT NULL |
| Perfil | nome | String | Perfil | nome | varchar(100) | UNIQUE; NOT NULL |
| Perfil | descricao | String | Perfil | descricao | text | NOT NULL |
| Permissao | id | UUID | Permissao | id | uuid | PK; NOT NULL |
| Permissao | acao | String | Permissao | acao | varchar(100) | UNIQUE; NOT NULL |
| Permissao | descricao | String | Permissao | descricao | text | NOT NULL |
| Usuario–Perfil | Usuario (extremo 0..\*) | Usuario | UsuarioPerfil | usuarioId | uuid | PK composta; FK → Usuario.id; NOT NULL; RESTRICT |
| Usuario–Perfil | Perfil (extremo 1..\*) | Perfil | UsuarioPerfil | perfilId | uuid | PK composta; FK → Perfil.id; NOT NULL; RESTRICT |
| Perfil–Permissao | Perfil (extremo 0..\*) | Perfil | PerfilPermissao | perfilId | uuid | PK composta; FK → Perfil.id; NOT NULL; RESTRICT |
| Perfil–Permissao | Permissao (extremo 1..\*) | Permissao | PerfilPermissao | permissaoId | uuid | PK composta; FK → Permissao.id; NOT NULL; RESTRICT |

### Módulo Administração

| Classe / Associação (OO) | Atributo / Papel (OO) | Tipo OO | Tabela Relacional | Coluna Relacional | Tipo SQL | Papel / Restrição (PK, FK, UNIQUE, CHECK, NULL/NOT NULL) |
|---|---|---|---|---|---|---|
| Administrador–Usuario | Usuario.id herdado | UUID | Administrador | id | uuid | PK; FK → Usuario.id; NOT NULL; RESTRICT; Joined 1:1 |
| Administrador | cargo | String | Administrador | cargo | varchar(100) | NOT NULL |
| RegistroAuditoria | id | UUID | RegistroAuditoria | id | uuid | PK; NOT NULL |
| RegistroAuditoria | dataHora | DateTime | RegistroAuditoria | dataHora | timestamptz | NOT NULL |
| RegistroAuditoria | acao | String | RegistroAuditoria | acao | varchar(100) | NOT NULL |
| RegistroAuditoria | recurso | String | RegistroAuditoria | recurso | varchar(150) | NOT NULL |
| RegistroAuditoria | detalhes | String | RegistroAuditoria | detalhes | text | NOT NULL; histórico sem DELETE físico |
| RegistroAuditoria–Usuario | Usuario (autor; extremo 1) | Usuario | RegistroAuditoria | usuarioId | uuid | FK → Usuario.id; NOT NULL; RESTRICT |

### Módulo Psicólogos

| Classe / Associação (OO) | Atributo / Papel (OO) | Tipo OO | Tabela Relacional | Coluna Relacional | Tipo SQL | Papel / Restrição (PK, FK, UNIQUE, CHECK, NULL/NOT NULL) |
|---|---|---|---|---|---|---|
| Psicologo–Usuario | Usuario.id herdado | UUID | Psicologo | id | uuid | PK; FK → Usuario.id; NOT NULL; RESTRICT; Joined 1:1 |
| Psicologo | crp | String | Psicologo | crp | varchar(20) | UNIQUE; NOT NULL |
| Abordagem | id | UUID | Abordagem | id | uuid | PK; NOT NULL |
| Abordagem | nome | String | Abordagem | nome | varchar(150) | UNIQUE; NOT NULL |
| Abordagem | descricao | String | Abordagem | descricao | text | NOT NULL |
| AreaAtuacao | id | UUID | AreaAtuacao | id | uuid | PK; NOT NULL |
| AreaAtuacao | nome | String | AreaAtuacao | nome | varchar(150) | UNIQUE; NOT NULL |
| AreaAtuacao | descricao | String | AreaAtuacao | descricao | text | NOT NULL |
| Psicologo–Abordagem | Psicologo (extremo 0..\*) | Psicologo | PsicologoAbordagem | psicologoId | uuid | PK composta; FK → Psicologo.id; NOT NULL; RESTRICT |
| Psicologo–Abordagem | Abordagem (extremo 0..\*) | Abordagem | PsicologoAbordagem | abordagemId | uuid | PK composta; FK → Abordagem.id; NOT NULL; RESTRICT |
| Psicologo–AreaAtuacao | Psicologo (extremo 0..\*) | Psicologo | PsicologoAreaAtuacao | psicologoId | uuid | PK composta; FK → Psicologo.id; NOT NULL; RESTRICT |
| Psicologo–AreaAtuacao | AreaAtuacao (extremo 1..\*) | AreaAtuacao | PsicologoAreaAtuacao | areaAtuacaoId | uuid | PK composta; FK → AreaAtuacao.id; NOT NULL; RESTRICT |

### Módulo Clientes/pacientes

| Classe / Associação (OO) | Atributo / Papel (OO) | Tipo OO | Tabela Relacional | Coluna Relacional | Tipo SQL | Papel / Restrição (PK, FK, UNIQUE, CHECK, NULL/NOT NULL) |
|---|---|---|---|---|---|---|
| ClientePaciente–Usuario | Usuario.id herdado | UUID | ClientePaciente | id | uuid | PK; FK → Usuario.id; NOT NULL; RESTRICT; Joined 1:1 |
| ClientePaciente | dataNascimento | Date [0..1] | ClientePaciente | dataNascimento | date | NULL |
| ClientePaciente | telefone | String [0..1] | ClientePaciente | telefone | varchar(30) | NULL |
| ClientePaciente | situacao | SituacaoCadastral | ClientePaciente | situacao | SituacaoCadastral (ENUM) | NOT NULL; PENDENTE/ATIVO/INATIVO |
| VinculoProfissional | id | UUID | VinculoProfissional | id | uuid | PK; NOT NULL; identidade própria |
| VinculoProfissional | dataInicio | Date | VinculoProfissional | dataInicio | date | NOT NULL; início da vigência |
| VinculoProfissional | dataFim | Date [0..1] | VinculoProfissional | dataFim | date | NULL; encerramento histórico |
| VinculoProfissional | ativo | Boolean | VinculoProfissional | ativo | boolean | NOT NULL; inativação lógica |
| ClientePaciente–VinculoProfissional | ClientePaciente (extremo 1) | ClientePaciente | VinculoProfissional | clientePacienteId | uuid | FK → ClientePaciente.id; NOT NULL; RESTRICT |
| VinculoProfissional–Psicologo | Psicologo (extremo 1) | Psicologo | VinculoProfissional | psicologoId | uuid | FK → Psicologo.id; NOT NULL; RESTRICT |

### Módulo Agenda

| Classe / Associação (OO) | Atributo / Papel (OO) | Tipo OO | Tabela Relacional | Coluna Relacional | Tipo SQL | Papel / Restrição (PK, FK, UNIQUE, CHECK, NULL/NOT NULL) |
|---|---|---|---|---|---|---|
| Disponibilidade | id | UUID | Disponibilidade | id | uuid | PK; NOT NULL |
| Disponibilidade | diaSemana | DiaSemana | Disponibilidade | diaSemana | DiaSemana (ENUM) | NOT NULL |
| Disponibilidade | horaInicio | LocalTime | Disponibilidade | horaInicio | time | CHECK chk_disponibilidade_horario; NOT NULL |
| Disponibilidade | horaFim | LocalTime | Disponibilidade | horaFim | time | CHECK chk_disponibilidade_horario; NOT NULL; horaFim > horaInicio |
| Disponibilidade | ativa | Boolean | Disponibilidade | ativa | boolean | NOT NULL; inativação lógica |
| Disponibilidade–Psicologo | Psicologo (extremo 1) | Psicologo | Disponibilidade | psicologoId | uuid | FK → Psicologo.id; NOT NULL; RESTRICT |
| Agendamento | id | UUID | Agendamento | id | uuid | PK; NOT NULL |
| Agendamento | inicio | DateTime | Agendamento | inicio | timestamptz | CHECK chk_agendamento_periodo; NOT NULL |
| Agendamento | fim | DateTime | Agendamento | fim | timestamptz | CHECK chk_agendamento_periodo; NOT NULL; fim > inicio |
| Agendamento | estado | EstadoAgendamento | Agendamento | estado | EstadoAgendamento (ENUM) | CHECK chk_agendamento_motivo_cancelamento; NOT NULL |
| Agendamento | motivoCancelamento | String [0..1] | Agendamento | motivoCancelamento | varchar(500) | CHECK chk_agendamento_motivo_cancelamento; NULL condicional |
| Agendamento | criadoEm | DateTime | Agendamento | criadoEm | timestamptz | NOT NULL |
| Agendamento–Psicologo | Psicologo (extremo 1) | Psicologo | Agendamento | psicologoId | uuid | FK → Psicologo.id; NOT NULL; RESTRICT |
| Agendamento–ClientePaciente | ClientePaciente (extremo 1) | ClientePaciente | Agendamento | clientePacienteId | uuid | FK → ClientePaciente.id; NOT NULL; RESTRICT |

### Módulo Atendimento

| Classe / Associação (OO) | Atributo / Papel (OO) | Tipo OO | Tabela Relacional | Coluna Relacional | Tipo SQL | Papel / Restrição (PK, FK, UNIQUE, CHECK, NULL/NOT NULL) |
|---|---|---|---|---|---|---|
| Atendimento | id | UUID | Atendimento | id | uuid | PK; NOT NULL |
| Atendimento | inicio | DateTime | Atendimento | inicio | timestamptz | NOT NULL |
| Atendimento | duracaoMinutos | Integer [0..1] | Atendimento | duracaoMinutos | int | CHECK chk_atendimento_duracao_positiva; NULL; se presente, > 0 |
| Atendimento | tipo | TipoAtendimento | Atendimento | tipo | TipoAtendimento (ENUM) | NOT NULL |
| Atendimento | situacao | SituacaoAtendimento | Atendimento | situacao | SituacaoAtendimento (ENUM) | CHECK chk_atendimento_motivo_cancelamento; NOT NULL |
| Atendimento | motivoCancelamento | String [0..1] | Atendimento | motivoCancelamento | varchar(500) | CHECK chk_atendimento_motivo_cancelamento; NULL condicional |
| Atendimento–Agendamento | Agendamento (extremo 1) | Agendamento | Atendimento | agendamentoId | uuid | FK → Agendamento.id; UNIQUE; NOT NULL; RESTRICT; 0..1:1 |
| ItemHistorico | id | UUID | ItemHistorico | id | uuid | PK; NOT NULL |
| ItemHistorico | dataHora | DateTime | ItemHistorico | dataHora | timestamptz | NOT NULL |
| ItemHistorico | evento | String | ItemHistorico | evento | varchar(100) | NOT NULL |
| ItemHistorico | descricaoConceitual | String | ItemHistorico | descricaoConceitual | text | NOT NULL; somente conteúdo conceitual/fictício |
| Atendimento–ItemHistorico | Atendimento (extremo 1) | Atendimento | ItemHistorico | atendimentoId | uuid | FK → Atendimento.id; NOT NULL; RESTRICT |

### Módulo Inovação — Central de Notificações Multicanal

| Classe / Associação (OO) | Atributo / Papel (OO) | Tipo OO | Tabela Relacional | Coluna Relacional | Tipo SQL | Papel / Restrição (PK, FK, UNIQUE, CHECK, NULL/NOT NULL) |
|---|---|---|---|---|---|---|
| Notificacao | id | UUID | Notificacao | id | uuid | PK; NOT NULL |
| Notificacao | titulo | String | Notificacao | titulo | varchar(150) | NOT NULL |
| Notificacao | mensagem | String | Notificacao | mensagem | text | NOT NULL |
| Notificacao | canal | TipoCanal | Notificacao | canal | TipoCanal (ENUM) | NOT NULL; EMAIL/PUSH |
| Notificacao | situacao | SituacaoNotificacao | Notificacao | situacao | SituacaoNotificacao (ENUM) | NOT NULL |
| Notificacao | envioPrevisto | DateTime | Notificacao | envioPrevisto | timestamptz | NOT NULL |
| Notificacao | enviadaEm | DateTime [0..1] | Notificacao | enviadaEm | timestamptz | NULL |
| Notificacao | motivoFalha | String [0..1] | Notificacao | motivoFalha | varchar(500) | NULL |
| Notificacao–Usuario | Usuario (destinatário; extremo 1) | Usuario | Notificacao | usuarioId | uuid | FK → Usuario.id; NOT NULL; RESTRICT |

## Seção 3 — Verificação Bidirecional e Decisões de Mapeamento

### Comprovação OO para Relacional

| Elemento de origem | Quantidade UML | Destino relacional | Cobertura |
|---|---:|---|---:|
| Classes persistentes | 15 | 15 tabelas homônimas | 15/15 |
| Atributos persistentes | 64 | 64 colunas de domínio | 64/64 |
| Generalizações | 3 | 3 IDs compartilhados como PK/FK 1:1 | 3/3 |
| Associações persistentes | 13 | 17 colunas FK: oito em associativas N:M e nove nas demais associações | 13/13 |
| Enumerações | 7 | 7 CREATE TYPE AS ENUM e sete colunas tipadas | 7/7 |
| Elementos Strategy deliberadamente não persistentes | 3 | Nenhuma tabela; exclusão justificada abaixo | 3/3 |

### Comprovação Relacional para OO

| Estrutura relacional | Quantidade | Origem no domínio | Cobertura |
|---|---:|---|---:|
| Tabelas | 19 | 15 classes persistentes + 4 associativas N:M | 19/19 |
| Colunas totais | 84 | 64 atributos persistentes + 20 chaves técnicas | 84/84 |
| Chaves técnicas de herança | 3 | IDs herdados de Usuario nas três generalizações | 3/3 |
| Chaves técnicas de associação | 17 | Oito extremos das quatro relações N:M + nove extremos das demais associações | 17/17 |
| FKs com RESTRICT | 20 | Três heranças + 17 referências de associação | 20/20 |
| Atributos ou colunas órfãos | 0 | Toda coluna possui origem e todo atributo persistente possui destino | 0 |

A cobertura é, portanto, bidirecional: **15/15 classes, 64/64 atributos, 7/7 enums, 19/19 tabelas e 84/84 colunas rastreados**. As quatro associativas puras não são classes órfãs: derivam das quatro agregações N:M. As 20 chaves técnicas não são atributos órfãos: derivam das três heranças e dos 17 extremos de associação persistente.

### Decisões estruturais consolidadas

- **Herança Joined:** Usuario mantém os atributos comuns; Administrador, Psicologo e ClientePaciente mantêm apenas seus atributos próprios. O `id` de cada subclasse é PK e FK para Usuario, formando 1:1 por PK compartilhada.
- **N:M:** UsuarioPerfil, PerfilPermissao, PsicologoAbordagem e PsicologoAreaAtuacao usam PK composta pelas duas FKs, eliminando duplicação de pares e grupos repetitivos.
- **Classe associativa temporal:** VinculoProfissional conserva `id` próprio, `dataInicio`, `dataFim`, `ativo` e duas FKs obrigatórias. O encerramento é representado temporalmente, sem apagar o histórico.
- **Relação 0..1:1:** `Atendimento.agendamentoId` é NOT NULL UNIQUE. Psicologo e ClientePaciente são obtidos por Agendamento; não existem FKs diretas redundantes em Atendimento.
- **Fidelidade de tipos:** UUID→uuid, String→varchar(n)/text, Date→date, DateTime→timestamptz, LocalTime→time, Boolean→boolean, Integer→int e cada Enum UML→ENUM PostgreSQL homônimo.
- **Multiplicidades mínimas:** os mínimos 1..\* de Usuario–Perfil, Perfil–Permissao, Psicologo–AreaAtuacao e Atendimento–ItemHistorico exigem transações ou regras diferidas; FKs sozinhas garantem referência, mas não a presença mínima de filhos.

### Elementos puramente comportamentais não persistidos

**CanalNotificacao** é uma interface Strategy: define operações de envio e não possui identidade ou estado persistente. **CanalEmail** e **CanalPush** são implementações comportamentais desse contrato; suas configurações `remetente` e `provedor` pertencem à infraestrutura e não integram os atributos persistentes estabilizados. Por isso, nenhuma das três gera tabela, FK polimórfica ou colunas no DER.

A decisão de envio persistida é exclusivamente `Notificacao.canal`, do enum TipoCanal (`EMAIL`, `PUSH`). A execução polimórfica ocorre fora do modelo relacional, preservando a separação entre estado de domínio e comportamento de infraestrutura.

