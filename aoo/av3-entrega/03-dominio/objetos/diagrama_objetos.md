# Diagrama de Objetos — Explicação Técnica

## 1. Código-fonte e artefatos

- [Código PlantUML](diagrama_objetos.puml)
- [Visual em PNG de alta resolução](diagrama_objetos.png)

O diagrama representa 18 objetos de 14 tipos concretos persistentes, distribuídos pelos sete módulos. `Usuario` não é instanciada por ser abstrata. `CanalNotificacao`, `CanalEmail` e `CanalPush` também não são instanciadas, pois representam comportamento Strategy.

## 2. Explicação do Cenário — Snapshot Temporal

O retrato ocorre em **2026-11-24T10:00:00-03:00**, uma terça-feira. Nesse instante, `psicologo` e `cliente` possuem um `vinculo` profissional ativo, iniciado em 2026-01-10 e sem `dataFim`. Os três usuários concretos estão ativos e desbloqueados, com `motivoBloqueio = null`.

O agendamento ocorreu entre 09:00 e 10:00, estava `REALIZADO` e não possuía motivo de cancelamento. O atendimento vinculado a ele também ocorreu entre esse intervalo, com duração de 60 minutos, modalidade `PRESENCIAL` e situação `CONCLUIDO`. O item `itemAbertura` registra somente a abertura administrativa fictícia da sessão, sem qualquer conteúdo clínico.

A disponibilidade semanal do profissional ocorre às terças-feiras, entre 08:00 e 12:00, contendo integralmente o agendamento. Às 08:55, o administrador fictício registrou a confirmação administrativa. Às 10:00, horário do snapshot, existia ainda uma notificação `AGENDADA` para 10:05, pelo canal `EMAIL`; portanto, `enviadaEm` e `motivoFalha` permanecem nulos.

| Módulo | Objetos e relações representados no snapshot |
|---|---|
| Identidade e acesso | `perfilAdmin`, `perfilPsicologo` e `perfilCliente`, cada um reunindo sua própria `Permissao`. Cada usuário concreto possui exatamente um perfil. |
| Administração | `admin`, com os nove atributos herdados de Usuario e `cargo`; `auditoria` referencia esse administrador como autor. |
| Psicólogos | `psicologo`, com os atributos herdados e `crp`; adota uma `abordagem` e atua em uma `area`, cumprindo o mínimo de uma área. |
| Clientes/pacientes | `cliente`, com situação `ATIVO`; possui `vinculo`, que também referencia `psicologo`, formando o vínculo temporal N:M. |
| Agenda | `disponibilidade` pertence ao psicólogo e cobre o intervalo; `agendamento` referencia exatamente um psicólogo e um cliente. |
| Atendimento | `atendimento` referencia somente `agendamento`; compõe `itemAbertura`, cumprindo o mínimo 1..*. Não há links diretos redundantes para psicólogo ou cliente. |
| Inovação | `notificacao` destina-se a `cliente`, contém `canal = EMAIL` e não instancia nenhum objeto Strategy. |

## 3. Checklist de Validação do Cenário

### Instanciação e multiplicidades

| Verificação | Evidência no cenário | Resultado |
|---|---|---|
| Cobertura dos tipos concretos | 18 objetos de 14 tipos concretos persistentes; Perfil e Permissao possuem três instâncias cada. | APROVADO |
| Notação UML 2.x | As 18 instâncias utilizam `instancia : Classe`, sem estereótipos para representar o tipo. | APROVADO |
| Classe abstrata | Nenhuma instância de Usuario; admin, psicologo e cliente materializam os nove atributos herdados. | APROVADO |
| Strategy | Nenhuma instância de CanalNotificacao, CanalEmail ou CanalPush. | APROVADO |
| Usuario–Perfil | Três usuários e três links `possui`; cada usuário possui ao menos um Perfil. | APROVADO |
| Perfil–Permissao | Três perfis e três links `reúne`; cada perfil possui ao menos uma Permissao. | APROVADO |
| Psicologo–AreaAtuacao | `psicologo -- area`. | APROVADO |
| Psicologo–Abordagem | `psicologo -- abordagem`, embora a multiplicidade seja opcional. | APROVADO |
| VinculoProfissional | Links com `cliente` e `psicologo`; `ativo = true` e `dataFim = null`. | APROVADO |
| Atendimento–ItemHistorico | `atendimento -- itemAbertura`, garantindo ao menos um item composto. | APROVADO |
| Atendimento–Agendamento | Um único link `origina-se de`; nenhum outro atendimento disputa o agendamento no snapshot. | APROVADO |
| Participantes derivados | Nenhum link direto Atendimento–Psicologo ou Atendimento–ClientePaciente. | APROVADO |
| Total de links | 17 links de instância coerentes com as associações do modelo. | APROVADO |

### Enumerações utilizadas

| Enum do domínio | Valor no snapshot | Objeto.atributo |
|---|---|---|
| SituacaoCadastral | ATIVO | cliente.situacao |
| DiaSemana | TERCA | disponibilidade.diaSemana |
| EstadoAgendamento | REALIZADO | agendamento.estado |
| TipoAtendimento | PRESENCIAL | atendimento.tipo |
| SituacaoAtendimento | CONCLUIDO | atendimento.situacao |
| TipoCanal | EMAIL | notificacao.canal |
| SituacaoNotificacao | AGENDADA | notificacao.situacao |

### Invariantes, opcionais e privacidade

| Regra | Validação |
|---|---|
| Disponibilidade válida | 12:00:00 > 08:00:00; o agendamento 09:00–10:00 está contido no intervalo e ocorre em uma terça-feira. |
| Agendamento válido | 10:00 > 09:00; `estado = REALIZADO` e `motivoCancelamento = null`. |
| Atendimento coerente | `situacao = CONCLUIDO`, `duracaoMinutos = 60` e `motivoCancelamento = null`; duração compatível com o intervalo. |
| Notificação coerente | `situacao = AGENDADA`, `envioPrevisto` posterior ao snapshot, `enviadaEm = null` e `motivoFalha = null`. |
| Opcionais coerentes | `motivoBloqueio`, `dataNascimento`, `telefone`, `dataFim`, `motivoCancelamento`, `enviadaEm` e `motivoFalha` são null quando compatíveis com o estado dos objetos. |
| Identificadores fictícios | UUIDs sequenciais de demonstração, nomes explicitamente fictícios, e-mails no domínio reservado `.example`, três CPFs com exatamente 11 dígitos e CRP `CRP-FICT-0001`. |
| Credenciais | Apenas `senhaHash` com marcadores fictícios não funcionais; nenhuma senha em texto puro. |
| Ética | `descricaoConceitual` contém somente “Abertura administrativa da sessao ficticia.”; nenhum dado clínico ou pessoal real. |
| Exportação | Sintaxe PlantUML validada; PNG gerado em 300 DPI com fundo branco, sem sombras e sem corte de objetos. |

