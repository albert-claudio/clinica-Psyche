# Diagrama de Classes de Domínio

## Premissas explícitas da baseline

Os campos de inovação, casos de uso e regras de negócio não foram preenchidos. Por isso, as decisões abaixo são premissas de modelagem, e não requisitos oficialmente validados pelo grupo:

- Atores considerados: **Administrador, Psicologo e ClientePaciente**. Atendente não foi incluído por não haver caso de uso que justifique sua especialização.
- Funcionalidade de **Inovação** adotada: central de **notificações multicanal** (e-mail e push), desacoplada de Agenda por meio da camada de Aplicação.
- Cada Atendimento origina-se de exatamente um Agendamento; cada Agendamento possui no máximo um Atendimento.
- O vínculo entre ClientePaciente e Psicologo é temporal e N:M, reificado por VinculoProfissional.
- Nenhum exemplo contém dados reais de pacientes; o histórico é apenas conceitual.

## 1. Código PlantUML completo

```plantuml
@startuml diagrama_classes_dominio
title Diagrama de Classes de Domínio

skinparam dpi 300
top to bottom direction
skinparam backgroundColor #FFFFFF
skinparam classAttributeIconSize 0
skinparam shadowing false
skinparam linetype ortho
skinparam class {
  BackgroundColor #FFFFFF
  BorderColor #334155
  ArrowColor #475569
  ArrowThickness 2
  FontColor #0F172A
}
skinparam package {
  BackgroundColor #F8FAFC
  BorderColor #64748B
  FontColor #0F172A
}

package "Identidade e acesso" as Identidade {
  abstract class Usuario {
    - id: UUID
    - nome: String
    - email: String
    - cpf: String
    - senhaHash: String
    - ativo: Boolean
    - bloqueado: Boolean
    - motivoBloqueio: String [0..1]
    - criadoEm: DateTime
    + autenticar(senhaInformada: String): Boolean
    + alterarSenhaHash(novoHash: String): void
    + ativar(): void
    + desativar(): void
    + bloquear(motivo: String): void
    + desbloquear(): void
    + verificarPermissao(acao: String): Boolean
    + adicionarPerfil(perfil: Perfil): void
  }

  class Perfil {
    - id: UUID
    - nome: String
    - descricao: String
    + conceder(permissao: Permissao): void
    + revogar(permissao: Permissao): void
    + permite(acao: String): Boolean
  }

  class Permissao {
    - id: UUID
    - acao: String
    - descricao: String
    + correspondeA(acao: String): Boolean
  }

  Usuario "0..*" o-- "1..*" Perfil : possui >
  Perfil "0..*" o-- "1..*" Permissao : reúne >
}

package "Administração" as Administracao {
  class Administrador {
    - cargo: String
    + ativarUsuario(usuario: Usuario): void
    + bloquearUsuario(usuario: Usuario, motivo: String): void
    + auditar(acao: String, recurso: String, detalhes: String): RegistroAuditoria
  }

  class RegistroAuditoria {
    - id: UUID
    - dataHora: DateTime
    - acao: String
    - recurso: String
    - detalhes: String
    + pertenceAoPeriodo(inicio: DateTime, fim: DateTime): Boolean
    + descrever(): String
  }

  Administrador --|> Usuario
  RegistroAuditoria "0..*" --> "1" Usuario : registra autor >
}

package "Psicólogos" as Psicologos {
  class Psicologo {
    - crp: String
    + validarCRP(): Boolean
    + adicionarAbordagem(abordagem: Abordagem): void
    + removerAbordagem(abordagem: Abordagem): void
    + vincularArea(area: AreaAtuacao): void
    + atuaNaArea(area: AreaAtuacao): Boolean
  }

  class Abordagem {
    - id: UUID
    - nome: String
    - descricao: String
    + compativelCom(termo: String): Boolean
    + corrigirDescricao(novaDescricao: String): void
  }

  class AreaAtuacao {
    - id: UUID
    - nome: String
    - descricao: String
    + validar(): Boolean
    + correspondeA(nome: String): Boolean
  }

  Psicologo --|> Usuario
  Psicologo "0..*" o-- "0..*" Abordagem : adota >
  Psicologo "0..*" o-- "1..*" AreaAtuacao : atua em >
}
package "Clientes/pacientes" as Clientes {
  class ClientePaciente {
    - dataNascimento: Date [0..1]
    - telefone: String [0..1]
    - situacao: SituacaoCadastral
    + ativarCadastro(): void
    + inativarCadastro(): void
    + verificarMaioridade(dataReferencia: Date): Boolean
    + criarVinculo(psicologo: Psicologo): VinculoProfissional
    + encerrarVinculo(vinculo: VinculoProfissional, dataFim: Date): void
  }

  class VinculoProfissional {
    - id: UUID
    - dataInicio: Date
    - dataFim: Date [0..1]
    - ativo: Boolean
    + ativar(): void
    + encerrar(dataFim: Date): void
    + estaVigente(dataReferencia: Date): Boolean
  }

  enum SituacaoCadastral {
    PENDENTE
    ATIVO
    INATIVO
  }

  ClientePaciente --|> Usuario
  ClientePaciente "1" *-- "0..*" VinculoProfissional : possui >
  VinculoProfissional "0..*" --> "1" Psicologo : referencia >
}

package "Agenda" as Agenda {
  class Disponibilidade {
    - id: UUID
    - diaSemana: DiaSemana
    - horaInicio: LocalTime
    - horaFim: LocalTime
    - ativa: Boolean
    + ativar(): void
    + desativar(): void
    + validarHorario(): Boolean
    + contem(inicio: DateTime, fim: DateTime): Boolean
  }

  class Agendamento {
    - id: UUID
    - inicio: DateTime
    - fim: DateTime
    - estado: EstadoAgendamento
    - motivoCancelamento: String [0..1]
    - criadoEm: DateTime
    + confirmar(): void
    + cancelar(motivo: String): void
    + reagendar(novoInicio: DateTime, novoFim: DateTime): void
    + marcarComoRealizado(): void
    + conflitaCom(outro: Agendamento): Boolean
    + validarContra(disponibilidade: Disponibilidade): Boolean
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

  Disponibilidade "0..*" --* "1" Psicologo : agenda semanal de >
  Agendamento "0..*" --> "1" Psicologo : atribuído a >
  Agendamento "0..*" --> "1" ClientePaciente : reservado para >
}
package "Atendimento" as AtendimentoPkg {
  class Atendimento {
    - id: UUID
    - inicio: DateTime
    - duracaoMinutos: Integer [0..1]
    - tipo: TipoAtendimento
    - situacao: SituacaoAtendimento
    - motivoCancelamento: String [0..1]
    + concluir(duracaoMinutos: Integer): void
    + cancelar(motivo: String): void
    + adicionarItemHistorico(evento: String, descricaoConceitual: String): ItemHistorico
    + pertenceAoPsicologo(psicologo: Psicologo): Boolean
    + pertenceAoCliente(cliente: ClientePaciente): Boolean
  }

  class ItemHistorico {
    - id: UUID
    - dataHora: DateTime
    - evento: String
    - descricaoConceitual: String
    + pertenceAoPeriodo(inicio: DateTime, fim: DateTime): Boolean
    + descreverEvento(): String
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

  Atendimento "0..1" --> "1" Agendamento : origina-se de >
  Atendimento "1" *-- "1..*" ItemHistorico : registra >
  Atendimento ..> Psicologo : consulta via agendamento >
  Atendimento ..> ClientePaciente : consulta via agendamento >
}

package "Inovação\nCentral de Notificações Multicanal" as Inovacao {
  class Notificacao {
    - id: UUID
    - titulo: String
    - mensagem: String
    - canal: TipoCanal
    - situacao: SituacaoNotificacao
    - envioPrevisto: DateTime
    - enviadaEm: DateTime [0..1]
    - motivoFalha: String [0..1]
    + agendar(envioPrevisto: DateTime): void
    + marcarComoEnviada(dataHora: DateTime): void
    + registrarFalha(motivo: String): void
  }

  interface CanalNotificacao {
    + enviar(notificacao: Notificacao): Boolean
    + suporta(destinatario: Usuario): Boolean
    + canal(): TipoCanal
  }

  class CanalEmail {
    - remetente: String
    + enviar(notificacao: Notificacao): Boolean
    + suporta(destinatario: Usuario): Boolean
    + canal(): TipoCanal
  }

  class CanalPush {
    - provedor: String
    + enviar(notificacao: Notificacao): Boolean
    + suporta(destinatario: Usuario): Boolean
    + canal(): TipoCanal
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

  Notificacao "0..*" --> "1" Usuario : destina-se a >
  Notificacao ..> CanalNotificacao : utiliza >
  CanalEmail ..|> CanalNotificacao
  CanalPush ..|> CanalNotificacao
}

note right of Usuario
  E-mail e CPF são únicos.
  A senha informada apenas transita em memória;
  somente senhaHash pode ser persistida.
end note

note bottom of Agendamento
  O fim deve ser posterior ao início.
  Não pode haver sobreposição para o mesmo psicólogo
  ou cliente/paciente. Cancelamento exige motivo.
end note

note bottom of Atendimento
  Psicólogo e cliente são obtidos pelo Agendamento,
  evitando referências persistentes redundantes.
end note

note bottom of ItemHistorico
  Registro estritamente conceitual e fictício:
  não armazenar dados clínicos reais de pacientes.
end note

note bottom of Notificacao
  Central de Notificações Multicanal.
  Inovação referencia somente Usuario, de Identidade
  e acesso, permitindo notificar qualquer perfil.
  A integração com Agenda ocorre na camada de Aplicação.
end note

@enduml
```

### Arquivos da visão geral

- [Fonte PlantUML editável](diagrama_classes_dominio.puml)
- [PNG em alta resolução — gerado com `skinparam dpi 300`](diagrama_classes_dominio.png)
- [SVG vetorial — recomendado para ampliação e inserção no PDF](diagrama_classes_dominio.svg)

### Recortes ampliados por pacote

#### Identidade e acesso
![Identidade e acesso](recortes/01_identidade_e_acesso.png)

#### Administração
![Administração](recortes/02_administracao.png)

#### Psicólogos
![Psicólogos](recortes/03_psicologos.png)

#### Clientes/pacientes
![Clientes/pacientes](recortes/04_clientes_pacientes.png)

#### Agenda
![Agenda](recortes/05_agenda.png)

#### Atendimento — composição visível
![Atendimento e composição de ItemHistorico](recortes/06_atendimento.png)

#### Inovação — Central de Notificações Multicanal
![Central de Notificações Multicanal](recortes/07_inovacao_notificacoes.png)

## 2. Tabela de Responsabilidades e Princípios OO/SOLID

| Classe | Pacote | Responsabilidade Principal | Princípios OO / SOLID Aplicados |
|---|---|---|---|
| Usuario | Identidade e acesso | Controlar identidade, credencial segura, estado da conta e autorização. | SRP; encapsulamento; LSP nas especializações. |
| Perfil | Identidade e acesso | Agrupar permissões reutilizáveis e responder por autorizações. | SRP; OCP pela composição de permissões. |
| Permissao | Identidade e acesso | Representar uma ação autorizável e seu significado. | SRP; alta coesão; baixo acoplamento. |
| Administrador | Administração | Executar gestão de contas e produzir sua trilha de auditoria. | SRP; LSP; responsabilidade delegada a Usuario. |
| RegistroAuditoria | Administração | Representar um evento administrativo histórico consultável. | SRP; encapsulamento do histórico. |
| Psicologo | Psicólogos | Manter identidade profissional, CRP, abordagens e áreas de atuação. | SRP; LSP; agregação de catálogos independentes. |
| Abordagem | Psicólogos | Catalogar e consultar uma abordagem profissional. | SRP; reutilização; independência de ciclo de vida. |
| AreaAtuacao | Psicólogos | Catalogar e validar uma área de atuação. | SRP; alta coesão. |
| ClientePaciente | Clientes/pacientes | Manter cadastro administrativo e controlar seus vínculos profissionais. | SRP; LSP; encapsulamento do estado cadastral. |
| VinculoProfissional | Clientes/pacientes | Controlar vigência e estado da relação ClientePaciente–Psicologo. | SRP; classe associativa; elimina atributo solto em N:M. |
| Disponibilidade | Agenda | Validar e controlar intervalos semanais disponibilizados pelo Psicologo. | SRP; encapsulamento de invariantes temporais. |
| Agendamento | Agenda | Controlar horário, conflito e transições de estado da marcação. | SRP; encapsulamento da máquina de estados. |
| Atendimento | Atendimento | Controlar realização do atendimento e seu histórico conceitual. | SRP; composição; ausência de referências redundantes. |
| ItemHistorico | Atendimento | Representar um evento histórico vinculado a um Atendimento. | SRP; ciclo de vida subordinado ao todo. |
| Notificacao | Inovação | Controlar agendamento e resultado de uma comunicação ao Usuario. | SRP; OCP pela seleção polimórfica do canal. |
| CanalNotificacao | Inovação | Definir o contrato comum dos canais de envio. | DIP; OCP; contrato substituível (LSP). |
| CanalEmail | Inovação | Implementar o envio por e-mail sem alterar Notificacao. | SRP; LSP; DIP. |
| CanalPush | Inovação | Implementar o envio push sem alterar Notificacao. | SRP; LSP; DIP. |

## 3. Resumo Estruturado de Classes e Multiplicidades

### Convenções

- `[0..1]` indica atributo opcional; os demais atributos são obrigatórios.
- Atributos herdados aparecem somente em Usuario. Toda especialização compartilha o identificador da superclasse no futuro mapeamento Joined.
- CanalNotificacao é contrato comportamental; CanalEmail e CanalPush são implementações polimórficas, não entidades persistentes obrigatórias.
- Todas as associações (`--`, `-->`, `o--` e `*--`) declaram multiplicidades nas duas extremidades. Generalizações (`--|>`), realizações (`..|>`) e dependências (`..>`) não são associações e, por definição UML, não recebem multiplicidades.

### Identidade e acesso

- `Usuario(id: UUID, nome: String, email: String, cpf: String, senhaHash: String, ativo: Boolean, bloqueado: Boolean, motivoBloqueio: String [0..1], criadoEm: DateTime)`.
- `Perfil(id: UUID, nome: String, descricao: String)`.
- `Permissao(id: UUID, acao: String, descricao: String)`.
- Usuario–Perfil: cada Usuario possui `1..*` Perfis; cada Perfil agrupa `0..*` Usuarios (`N:M`, agregação).
- Perfil–Permissao: cada Perfil reúne `1..*` Permissoes; cada Permissao integra `0..*` Perfis (`N:M`, agregação).

### Administração

- `Administrador(cargo: String)` é um Usuario (generalização).
- `RegistroAuditoria(id: UUID, dataHora: DateTime, acao: String, recurso: String, detalhes: String)`.
- Usuario–RegistroAuditoria: `1` para `0..*`; cada registro referencia exatamente um autor Usuario. A operação `Administrador.auditar()` cria o registro sem impedir a auditoria de ações de outros tipos de usuário.

### Psicólogos

- `Psicologo(crp: String)` é um Usuario (generalização).
- `Abordagem(id: UUID, nome: String, descricao: String)`.
- `AreaAtuacao(id: UUID, nome: String, descricao: String)`.
- Psicologo–Abordagem: `0..*` para `0..*` (`N:M`, agregação).
- Psicologo–AreaAtuacao: cada Psicologo atua em `1..*` áreas; cada área reúne `0..*` Psicologos (`N:M`, agregação).
### Clientes/pacientes

- `ClientePaciente(dataNascimento: Date [0..1], telefone: String [0..1], situacao: SituacaoCadastral)` é um Usuario (generalização).
- `VinculoProfissional(id: UUID, dataInicio: Date, dataFim: Date [0..1], ativo: Boolean)`.
- `SituacaoCadastral = {PENDENTE, ATIVO, INATIVO}`; controla o cadastro administrativo, enquanto `Usuario.ativo/bloqueado` controla o acesso, sem duplicar a mesma regra.
- ClientePaciente–VinculoProfissional: `1` para `0..*`, composição.
- VinculoProfissional–Psicologo: `0..*` para `1`; com a composição anterior, resolve o vínculo temporal `N:M` entre ClientePaciente e Psicologo.

### Agenda

- `Disponibilidade(id: UUID, diaSemana: DiaSemana, horaInicio: LocalTime, horaFim: LocalTime, ativa: Boolean)`.
- `Agendamento(id: UUID, inicio: DateTime, fim: DateTime, estado: EstadoAgendamento, motivoCancelamento: String [0..1], criadoEm: DateTime)`.
- `DiaSemana = {SEGUNDA, TERCA, QUARTA, QUINTA, SEXTA, SABADO, DOMINGO}`.
- `EstadoAgendamento = {PENDENTE, CONFIRMADO, CANCELADO, REALIZADO}`.
- Psicologo–Disponibilidade: `1` para `0..*`, composição; cada Disponibilidade pertence a exatamente um Psicologo.
- Psicologo–Agendamento: `1` para `0..*`; cada Agendamento possui exatamente um Psicologo.
- ClientePaciente–Agendamento: `1` para `0..*`; cada Agendamento possui exatamente um ClientePaciente.
- Agendamento apenas valida contra Disponibilidade por operação; não guarda uma segunda referência persistente ao profissional por meio dela.

### Atendimento

- `Atendimento(id: UUID, inicio: DateTime, duracaoMinutos: Integer [0..1], tipo: TipoAtendimento, situacao: SituacaoAtendimento, motivoCancelamento: String [0..1])`.
- `ItemHistorico(id: UUID, dataHora: DateTime, evento: String, descricaoConceitual: String)`.
- `TipoAtendimento = {PRESENCIAL, REMOTO}`.
- `SituacaoAtendimento = {EM_ANDAMENTO, CONCLUIDO, CANCELADO}`.
- Agendamento–Atendimento: cada Agendamento possui `0..1` Atendimento; cada Atendimento referencia exatamente `1` Agendamento (`1:1` opcional no lado do Agendamento).
- Atendimento–ItemHistorico: `1` para `1..*`, composição com losango preenchido no lado de Atendimento; cada atendimento possui ao menos o evento histórico de sua abertura e cada item pertence a exatamente um atendimento.
- Atendimento consulta Psicologo e ClientePaciente por meio de Agendamento; essas dependências derivadas não devem gerar FKs redundantes no DER.

### Inovação — Central de Notificações Multicanal

- `Notificacao(id: UUID, titulo: String, mensagem: String, canal: TipoCanal, situacao: SituacaoNotificacao, envioPrevisto: DateTime, enviadaEm: DateTime [0..1], motivoFalha: String [0..1])`.
- `CanalEmail(remetente: String)` e `CanalPush(provedor: String)` realizam CanalNotificacao.
- `TipoCanal = {EMAIL, PUSH}` e `SituacaoNotificacao = {AGENDADA, ENVIADA, FALHA}`.
- Usuario–Notificacao: `1` para `0..*`; cada Notificacao possui exatamente um destinatario Usuario. Como Administrador, Psicologo e ClientePaciente são especializações de Usuario, qualquer perfil pode ser notificado sem criar dependências adicionais de Inovação para outros pacotes.
- Notificacao depende de CanalNotificacao apenas para envio; a dependência comportamental não exige FK polimórfica.

### Restrições e diretrizes para o DER

- Restrições de unicidade propostas: `Usuario.email`, `Usuario.cpf`, `Psicologo.crp`, `Perfil.nome`, `Permissao.acao`, `Abordagem.nome` e `AreaAtuacao.nome`.
- Usar Joined para as três generalizações; a PK de cada subclasse também será FK para Usuario.
- Criar entidades associativas para Usuario–Perfil, Perfil–Permissao, Psicologo–Abordagem e Psicologo–AreaAtuacao. VinculoProfissional já é a entidade associativa com atributos próprios.
- `fim > inicio`, `horaFim > horaInicio` e duração positiva são invariantes; conflito de Agenda e unicidade de vínculo ativo exigem regra transacional adicional.
- Não excluir fisicamente usuários, vínculos, agendamentos, atendimentos ou históricos: usar os estados e atributos de vigência modelados.
- Não persistir senha em texto puro nem dados clínicos reais. Interfaces e implementações de canal permanecem fora do DER, salvo decisão arquitetural explícita em contrário.
