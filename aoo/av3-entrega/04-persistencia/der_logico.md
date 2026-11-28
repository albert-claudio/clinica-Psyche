# DER Lógico e Mapeamento Objeto-Relacional

O modelo utiliza PostgreSQL como referência de tipos. Os nomes das classes, tabelas, atributos e colunas de domínio foram preservados. Colunas terminadas em `Id` são técnicas e derivam exclusivamente das associações fornecidas.

## 1. Código DBML completo

```dbml
Project DER_Logico_Plataforma_Psicologos {
  database_type: 'PostgreSQL'
  Note: 'DER lógico normalizado até 3FN. Exclusão física de históricos é proibida por regra de negócio.'
}

enum SituacaoCadastral {
  PENDENTE
  ATIVO
  INATIVO
}

enum DiaSemana {
  SEGUNDA
  TERCA
  QUARTA
  QUINTA
  SEXTA
  SABADO
  DOMINGO
}

enum EstadoAgendamento {
  PENDENTE
  CONFIRMADO
  CANCELADO
  REALIZADO
}

enum TipoAtendimento {
  PRESENCIAL
  REMOTO
}

enum SituacaoAtendimento {
  EM_ANDAMENTO
  CONCLUIDO
  CANCELADO
}

enum TipoCanal {
  EMAIL
  PUSH
}

enum SituacaoNotificacao {
  AGENDADA
  ENVIADA
  FALHA
}

// Pacote: Identidade e acesso
Table Usuario {
  id uuid [pk, not null]
  nome varchar(150) [not null]
  email varchar(254) [not null, unique]
  cpf char(11) [not null, unique, note: 'Armazenar somente os 11 dígitos, em formato canônico.']
  senhaHash varchar(255) [not null, note: 'Somente hash criptográfico; senha em texto puro é proibida.']
  ativo boolean [not null]
  bloqueado boolean [not null]
  motivoBloqueio varchar(500) [null]
  criadoEm timestamptz [not null]

  Note: 'Superclasse abstrata no domínio. Inativação e bloqueio substituem a exclusão física.'
}
// Pacote: Administração — especialização Joined de Usuario
Table Administrador {
  id uuid [pk, not null]
  cargo varchar(100) [not null]
}

// Pacote: Psicólogos — especialização Joined de Usuario
Table Psicologo {
  id uuid [pk, not null]
  crp varchar(20) [not null, unique]
}

// Pacote: Clientes/pacientes — especialização Joined de Usuario
Table ClientePaciente {
  id uuid [pk, not null]
  dataNascimento date [null]
  telefone varchar(30) [null]
  situacao SituacaoCadastral [not null]

  Note: 'A situação cadastral é administrativa e não substitui os controles de acesso em Usuario.'
}

// Pacote: Identidade e acesso
Table Perfil {
  id uuid [pk, not null]
  nome varchar(100) [not null, unique]
  descricao text [not null]
}

Table Permissao {
  id uuid [pk, not null]
  acao varchar(100) [not null, unique]
  descricao text [not null]
}

// Entidade associativa: resolve Usuario N:M Perfil
Table UsuarioPerfil {
  usuarioId uuid [not null]
  perfilId uuid [not null]

  indexes {
    (usuarioId, perfilId) [pk]
  }
}

// Entidade associativa: resolve Perfil N:M Permissao
Table PerfilPermissao {
  perfilId uuid [not null]
  permissaoId uuid [not null]

  indexes {
    (perfilId, permissaoId) [pk]
  }
}

// Pacote: Administração
Table RegistroAuditoria {
  id uuid [pk, not null]
  dataHora timestamptz [not null]
  acao varchar(100) [not null]
  recurso varchar(150) [not null]
  detalhes text [not null]
  usuarioId uuid [not null]

  Note: 'Registro histórico; não utilizar exclusão física.'
}
// Pacote: Psicólogos
Table Abordagem {
  id uuid [pk, not null]
  nome varchar(150) [not null, unique]
  descricao text [not null]
}

Table AreaAtuacao {
  id uuid [pk, not null]
  nome varchar(150) [not null, unique]
  descricao text [not null]
}

// Entidade associativa: resolve Psicologo N:M Abordagem
Table PsicologoAbordagem {
  psicologoId uuid [not null]
  abordagemId uuid [not null]

  indexes {
    (psicologoId, abordagemId) [pk]
  }
}

// Entidade associativa: resolve Psicologo N:M AreaAtuacao
Table PsicologoAreaAtuacao {
  psicologoId uuid [not null]
  areaAtuacaoId uuid [not null]

  indexes {
    (psicologoId, areaAtuacaoId) [pk]
  }
}

// Pacote: Clientes/pacientes
Table VinculoProfissional {
  id uuid [pk, not null]
  dataInicio date [not null]
  dataFim date [null]
  ativo boolean [not null]
  clientePacienteId uuid [not null]
  psicologoId uuid [not null]

  Note: 'Classe associativa temporal. Encerrar com dataFim e ativo=false; não excluir o histórico.'
}

// Pacote: Agenda
Table Disponibilidade {
  id uuid [pk, not null]
  diaSemana DiaSemana [not null]
  horaInicio time [not null]
  horaFim time [not null]
  ativa boolean [not null]
  psicologoId uuid [not null]

  checks {
    `horaFim > horaInicio` [name: 'chk_disponibilidade_horario']
  }

  Note: 'Composição com Psicologo. Horário validado por chk_disponibilidade_horario.'
}

Table Agendamento {
  id uuid [pk, not null]
  inicio timestamptz [not null]
  fim timestamptz [not null]
  estado EstadoAgendamento [not null]
  motivoCancelamento varchar(500) [null]
  criadoEm timestamptz [not null]
  psicologoId uuid [not null]
  clientePacienteId uuid [not null]

  checks {
    `fim > inicio` [name: 'chk_agendamento_periodo']
    `estado <> 'CANCELADO' OR (motivoCancelamento IS NOT NULL AND btrim(motivoCancelamento) <> '')` [name: 'chk_agendamento_motivo_cancelamento']
  }

  Note: 'Período e cancelamento possuem CHECK; a ausência de sobreposição exige controle transacional entre registros.'
}
// Pacote: Atendimento
Table Atendimento {
  id uuid [pk, not null]
  inicio timestamptz [not null]
  duracaoMinutos int [null]
  tipo TipoAtendimento [not null]
  situacao SituacaoAtendimento [not null]
  motivoCancelamento varchar(500) [null]
  agendamentoId uuid [not null, unique]

  checks {
    `duracaoMinutos IS NULL OR duracaoMinutos > 0` [name: 'chk_atendimento_duracao_positiva']
    `situacao <> 'CANCELADO' OR (motivoCancelamento IS NOT NULL AND btrim(motivoCancelamento) <> '')` [name: 'chk_atendimento_motivo_cancelamento']
  }

  Note: 'O UNIQUE em agendamentoId implementa 0..1 Atendimento por Agendamento. Duração e cancelamento possuem CHECK.'
}

Table ItemHistorico {
  id uuid [pk, not null]
  dataHora timestamptz [not null]
  evento varchar(100) [not null]
  descricaoConceitual text [not null]
  atendimentoId uuid [not null]

  Note: 'Composição com Atendimento. Conteúdo exclusivamente conceitual; dados clínicos reais são proibidos.'
}

// Pacote: Inovação — Central de Notificações Multicanal
Table Notificacao {
  id uuid [pk, not null]
  titulo varchar(150) [not null]
  mensagem text [not null]
  canal TipoCanal [not null]
  situacao SituacaoNotificacao [not null]
  envioPrevisto timestamptz [not null]
  enviadaEm timestamptz [null]
  motivoFalha varchar(500) [null]
  usuarioId uuid [not null]

  Note: 'Pode destinar-se a qualquer especialização de Usuario sem depender de outros pacotes.'
}
// Herança Joined: PK da subclasse também é FK da superclasse (1:1)
Ref fk_administrador_usuario: Usuario.id - Administrador.id [delete: restrict, update: restrict]
Ref fk_psicologo_usuario: Usuario.id - Psicologo.id [delete: restrict, update: restrict]
Ref fk_cliente_paciente_usuario: Usuario.id - ClientePaciente.id [delete: restrict, update: restrict]

// Resolução de N:M e demais associações de Identidade e acesso
Ref fk_usuario_perfil_usuario: Usuario.id < UsuarioPerfil.usuarioId [delete: restrict, update: restrict]
Ref fk_usuario_perfil_perfil: Perfil.id < UsuarioPerfil.perfilId [delete: restrict, update: restrict]
Ref fk_perfil_permissao_perfil: Perfil.id < PerfilPermissao.perfilId [delete: restrict, update: restrict]
Ref fk_perfil_permissao_permissao: Permissao.id < PerfilPermissao.permissaoId [delete: restrict, update: restrict]
Ref fk_registro_auditoria_usuario: Usuario.id < RegistroAuditoria.usuarioId [delete: restrict, update: restrict]

// Psicólogos e vínculos
Ref fk_psicologo_abordagem_psicologo: Psicologo.id < PsicologoAbordagem.psicologoId [delete: restrict, update: restrict]
Ref fk_psicologo_abordagem_abordagem: Abordagem.id < PsicologoAbordagem.abordagemId [delete: restrict, update: restrict]
Ref fk_psicologo_area_psicologo: Psicologo.id < PsicologoAreaAtuacao.psicologoId [delete: restrict, update: restrict]
Ref fk_psicologo_area_area: AreaAtuacao.id < PsicologoAreaAtuacao.areaAtuacaoId [delete: restrict, update: restrict]
Ref fk_vinculo_cliente: ClientePaciente.id < VinculoProfissional.clientePacienteId [delete: restrict, update: restrict]
Ref fk_vinculo_psicologo: Psicologo.id < VinculoProfissional.psicologoId [delete: restrict, update: restrict]

// Agenda
Ref fk_disponibilidade_psicologo: Psicologo.id < Disponibilidade.psicologoId [delete: restrict, update: restrict]
Ref fk_agendamento_psicologo: Psicologo.id < Agendamento.psicologoId [delete: restrict, update: restrict]
Ref fk_agendamento_cliente: ClientePaciente.id < Agendamento.clientePacienteId [delete: restrict, update: restrict]

// Atendimento e Inovação
Ref fk_atendimento_agendamento: Agendamento.id - Atendimento.agendamentoId [delete: restrict, update: restrict]
Ref fk_item_historico_atendimento: Atendimento.id < ItemHistorico.atendimentoId [delete: restrict, update: restrict]
Ref fk_notificacao_usuario: Usuario.id < Notificacao.usuarioId [delete: restrict, update: restrict]

```
## 2. Tabela de Mapeamento Objeto-Relacional

| Classe de Domínio | Entidade/Tabela Lógica | Chaves (PK/FK) e Restrições | Observação (Herança / Associativa / Regra) |
|---|---|---|---|
| Usuario | Usuario | PK `id`; UNIQUE `email`, `cpf`; NN em todos, exceto `motivoBloqueio`. | Superclasse abstrata persistida; armazena somente `senhaHash`; inativação e bloqueio lógicos. |
| Administrador | Administrador | PK e FK `id → Usuario.id`; NN `cargo`. | Herança Joined; relação 1:1 com Usuario. |
| Psicologo | Psicologo | PK e FK `id → Usuario.id`; UNIQUE e NN `crp`. | Herança Joined; relação 1:1 com Usuario. |
| ClientePaciente | ClientePaciente | PK e FK `id → Usuario.id`; NN `situacao`; opcionais `dataNascimento`, `telefone`. | Herança Joined; situação cadastral separada do acesso. |
| Perfil | Perfil | PK `id`; UNIQUE e NN `nome`; demais atributos NN. | Catálogo independente; nome único evita duplicação; N:M resolvidos por associativas. |
| Permissao | Permissao | PK `id`; UNIQUE e NN `acao`; demais atributos NN. | Ação única evita duplicação; N:M com Perfil resolvido por PerfilPermissao. |
| RegistroAuditoria | RegistroAuditoria | PK `id`; FK NN `usuarioId → Usuario.id`; demais atributos NN. | Cada registro possui um autor; usuário possui 0..* registros; histórico sem exclusão física. |
| Abordagem | Abordagem | PK `id`; UNIQUE e NN `nome`; demais atributos NN. | Nome único evita duplicação; N:M com Psicologo resolvido por PsicologoAbordagem. |
| AreaAtuacao | AreaAtuacao | PK `id`; UNIQUE e NN `nome`; demais atributos NN. | Nome único evita duplicação; N:M com Psicologo resolvido por PsicologoAreaAtuacao. |
| VinculoProfissional | VinculoProfissional | PK `id`; FKs NN `clientePacienteId` e `psicologoId`; opcional `dataFim`. | Classe associativa temporal com identidade própria; `ativo` e `dataFim` preservam o histórico. |
| Disponibilidade | Disponibilidade | PK `id`; FK NN `psicologoId`; CHECK `chk_disponibilidade_horario`; demais atributos NN. | Composição Psicologo 1:0..* Disponibilidade; CHECK garante `horaFim > horaInicio`. |
| Agendamento | Agendamento | PK `id`; FKs NN; CHECKs `chk_agendamento_periodo`, `chk_agendamento_motivo_cancelamento`; opcional `motivoCancelamento`. | Cada marcação possui profissional e cliente; período válido e motivo não vazio quando CANCELADO. |
| Atendimento | Atendimento | PK `id`; FK NN e UNIQUE `agendamentoId`; CHECKs `chk_atendimento_duracao_positiva`, `chk_atendimento_motivo_cancelamento`. | UNIQUE implementa 0..1 por Agendamento; duração positiva e motivo não vazio quando CANCELADO. |
| ItemHistorico | ItemHistorico | PK `id`; FK NN `atendimentoId`; demais atributos NN. | Composição Atendimento 1:1..* ItemHistorico; mínimo exigido por transação; conteúdo apenas conceitual. |
| Notificacao | Notificacao | PK `id`; FK NN `usuarioId`; opcionais `enviadaEm`, `motivoFalha`. | Inovação referencia somente Identidade e acesso; qualquer subclasse de Usuario pode ser destinatária. |
| Associação Usuario–Perfil | UsuarioPerfil | PK composta `(usuarioId, perfilId)`; ambas também são FKs NN. | Resolve N:M e impede duplicação do mesmo par. |
| Associação Perfil–Permissao | PerfilPermissao | PK composta `(perfilId, permissaoId)`; ambas também são FKs NN. | Resolve N:M e impede duplicação do mesmo par. |
| Associação Psicologo–Abordagem | PsicologoAbordagem | PK composta `(psicologoId, abordagemId)`; ambas também são FKs NN. | Resolve N:M e impede duplicação do mesmo par. |
| Associação Psicologo–AreaAtuacao | PsicologoAreaAtuacao | PK composta `(psicologoId, areaAtuacaoId)`; ambas também são FKs NN. | Resolve N:M e impede duplicação do mesmo par. |

**Não persistentes:** `CanalNotificacao`, `CanalEmail` e `CanalPush` não foram convertidas em tabelas, pois são contratos/estratégias comportamentais. Os valores `EMAIL` e `PUSH` permanecem atomicamente em `Notificacao.canal`.

## 3. Justificativas Técnicas para o Dossiê

### Correspondência e rastreabilidade

Foram mapeadas as 15 classes persistentes para tabelas de mesmo nome, com os atributos de domínio preservados como colunas. As quatro tabelas adicionais são exclusivamente resoluções técnicas de associações N:M. As colunas de FK também são técnicas: representam navegações do modelo UML e não criam novos conceitos de domínio.

### Herança: Tabela por Subclasse (Joined)

`Usuario` mantém os atributos comuns e as restrições de identidade e acesso. `Administrador`, `Psicologo` e `ClientePaciente` possuem somente seus atributos especializados. Em cada subclasse, `id` é simultaneamente PK e FK para `Usuario.id`; por ser único, estabelece a relação 1:1 exigida pela estratégia Joined. Isso evita tanto uma tabela única com muitas colunas nulas quanto a repetição dos dados comuns em tabelas independentes. A impossibilidade de instanciar a superclasse abstrata isoladamente é uma regra de cobertura da aplicação, pois FKs relacionais não impõem essa restrição entre as três especializações.

### Resolução de N:M e cardinalidades

As relações Usuario–Perfil, Perfil–Permissao, Psicologo–Abordagem e Psicologo–AreaAtuacao foram convertidas em tabelas associativas com PK composta pelas duas FKs. A PK impede pares repetidos e cada FK garante referência válida. `VinculoProfissional` permanece entidade própria porque já era uma classe persistente com identidade, vigência e estado.

Nas relações 1:N, a FK fica no lado N e é `NOT NULL` quando a multiplicidade do lado 1 é obrigatória. Em Atendimento–Agendamento, `Atendimento.agendamentoId` é `NOT NULL` e `UNIQUE`: todo atendimento tem um agendamento, e cada agendamento possui no máximo um atendimento. Multiplicidades mínimas `1..*` — como pelo menos um ItemHistorico por Atendimento — exigem transação que crie o todo e sua primeira parte, pois uma FK simples não impede temporariamente um registro-pai sem filhos.

### Normalização até 3FN

O modelo atende à 1FN porque os atributos são atômicos e os conjuntos repetitivos foram separados. Atende à 2FN porque os atributos não chave dependem da chave inteira; as associativas possuem apenas as FKs que formam sua PK composta. Atende à 3FN porque não há atributos não chave dependendo de outros atributos não chave. Em particular, Atendimento não repete `psicologoId` ou `clientePacienteId`, pois esses participantes já são determinados por seu Agendamento. Catálogos, vínculos, eventos e associações possuem responsabilidades e chaves próprias.

### Integridade referencial e regras complementares

Todas as FKs usam `delete: restrict` e `update: restrict` para preservar referências e a estabilidade dos identificadores. Possuem unicidade explícita: `Usuario.email`, `Usuario.cpf`, `Psicologo.crp`, `Perfil.nome`, `Permissao.acao`, `Abordagem.nome` e `AreaAtuacao.nome`. Os enums mantêm domínios fechados e atômicos.

Os blocos `checks` do DBML formalizam cinco constraints nomeadas:

- `chk_disponibilidade_horario`: `horaFim > horaInicio`;
- `chk_agendamento_periodo`: `fim > inicio`;
- `chk_agendamento_motivo_cancelamento`: quando `estado = 'CANCELADO'`, exige motivo não nulo e não vazio;
- `chk_atendimento_duracao_positiva`: `duracaoMinutos IS NULL OR duracaoMinutos > 0`;
- `chk_atendimento_motivo_cancelamento`: quando `situacao = 'CANCELADO'`, exige motivo não nulo e não vazio.

O uso de `btrim` impede que um texto composto somente por espaços satisfaça a obrigatoriedade do motivo. A ausência de sobreposição de Agendamento permanece como regra transacional, pois envolve comparação entre várias linhas e não pode ser garantida por um CHECK de linha.

### Integridade histórica e inativação lógica

Usuários são desativados ou bloqueados; clientes possuem situação cadastral; vínculos e disponibilidades possuem indicadores de atividade; agendamentos, atendimentos e notificações possuem estados. Esses mecanismos substituem a remoção de registros com histórico. `delete: restrict` protege registros referenciados, mas não impede sozinho todo comando `DELETE`: a proibição de exclusão física deve também ser garantida por permissões, serviços de aplicação e, se exigido, triggers de auditoria. RegistroAuditoria e ItemHistorico devem ser tratados como históricos de apenas acréscimo.

### Segurança, privacidade e ética

A única representação de credencial é `Usuario.senhaHash`, obrigatória e com espaço para algoritmos atuais de hash. Nenhuma coluna aceita ou representa senha em texto puro. O DER não contém dados de exemplo nem dados reais de pacientes. `ItemHistorico.descricaoConceitual` permanece restrito a conteúdo conceitual e fictício, sem prontuário ou informação clínica real.

