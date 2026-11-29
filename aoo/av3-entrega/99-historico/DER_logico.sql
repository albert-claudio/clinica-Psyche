CREATE TABLE `Usuario` (
  `id` uuid PRIMARY KEY NOT NULL,
  `nome` varchar(150) NOT NULL,
  `email` varchar(254) UNIQUE NOT NULL,
  `cpf` char(11) UNIQUE NOT NULL COMMENT 'Armazenar somente os 11 dígitos, em formato canônico.',
  `senhaHash` varchar(255) NOT NULL COMMENT 'Somente hash criptográfico; senha em texto puro é proibida.',
  `ativo` boolean NOT NULL,
  `bloqueado` boolean NOT NULL,
  `motivoBloqueio` varchar(500),
  `criadoEm` timestamptz NOT NULL
);

CREATE TABLE `Administrador` (
  `id` uuid PRIMARY KEY NOT NULL,
  `cargo` varchar(100) NOT NULL
);

CREATE TABLE `Psicologo` (
  `id` uuid PRIMARY KEY NOT NULL,
  `crp` varchar(20) UNIQUE NOT NULL
);

CREATE TABLE `ClientePaciente` (
  `id` uuid PRIMARY KEY NOT NULL,
  `dataNascimento` date,
  `telefone` varchar(30),
  `situacao` ENUM ('PENDENTE', 'ATIVO', 'INATIVO') NOT NULL
);

CREATE TABLE `Perfil` (
  `id` uuid PRIMARY KEY NOT NULL,
  `nome` varchar(100) UNIQUE NOT NULL,
  `descricao` text NOT NULL
);

CREATE TABLE `Permissao` (
  `id` uuid PRIMARY KEY NOT NULL,
  `acao` varchar(100) UNIQUE NOT NULL,
  `descricao` text NOT NULL
);

CREATE TABLE `UsuarioPerfil` (
  `usuarioId` uuid NOT NULL,
  `perfilId` uuid NOT NULL,
  PRIMARY KEY (`usuarioId`, `perfilId`)
);

CREATE TABLE `PerfilPermissao` (
  `perfilId` uuid NOT NULL,
  `permissaoId` uuid NOT NULL,
  PRIMARY KEY (`perfilId`, `permissaoId`)
);

CREATE TABLE `RegistroAuditoria` (
  `id` uuid PRIMARY KEY NOT NULL,
  `dataHora` timestamptz NOT NULL,
  `acao` varchar(100) NOT NULL,
  `recurso` varchar(150) NOT NULL,
  `detalhes` text NOT NULL,
  `usuarioId` uuid NOT NULL
);

CREATE TABLE `Abordagem` (
  `id` uuid PRIMARY KEY NOT NULL,
  `nome` varchar(150) UNIQUE NOT NULL,
  `descricao` text NOT NULL
);

CREATE TABLE `AreaAtuacao` (
  `id` uuid PRIMARY KEY NOT NULL,
  `nome` varchar(150) UNIQUE NOT NULL,
  `descricao` text NOT NULL
);

CREATE TABLE `PsicologoAbordagem` (
  `psicologoId` uuid NOT NULL,
  `abordagemId` uuid NOT NULL,
  PRIMARY KEY (`psicologoId`, `abordagemId`)
);

CREATE TABLE `PsicologoAreaAtuacao` (
  `psicologoId` uuid NOT NULL,
  `areaAtuacaoId` uuid NOT NULL,
  PRIMARY KEY (`psicologoId`, `areaAtuacaoId`)
);

CREATE TABLE `VinculoProfissional` (
  `id` uuid PRIMARY KEY NOT NULL,
  `dataInicio` date NOT NULL,
  `dataFim` date,
  `ativo` boolean NOT NULL,
  `clientePacienteId` uuid NOT NULL,
  `psicologoId` uuid NOT NULL
);

CREATE TABLE `Disponibilidade` (
  `id` uuid PRIMARY KEY NOT NULL,
  `diaSemana` ENUM ('SEGUNDA', 'TERCA', 'QUARTA', 'QUINTA', 'SEXTA', 'SABADO', 'DOMINGO') NOT NULL,
  `horaInicio` time NOT NULL,
  `horaFim` time NOT NULL,
  `ativa` boolean NOT NULL,
  `psicologoId` uuid NOT NULL,
  CONSTRAINT `chk_disponibilidade_horario` CHECK (horaFim > horaInicio)
);

CREATE TABLE `Agendamento` (
  `id` uuid PRIMARY KEY NOT NULL,
  `inicio` timestamptz NOT NULL,
  `fim` timestamptz NOT NULL,
  `estado` ENUM ('PENDENTE', 'CONFIRMADO', 'CANCELADO', 'REALIZADO') NOT NULL,
  `motivoCancelamento` varchar(500),
  `criadoEm` timestamptz NOT NULL,
  `psicologoId` uuid NOT NULL,
  `clientePacienteId` uuid NOT NULL,
  CONSTRAINT `chk_agendamento_periodo` CHECK (fim > inicio),
  CONSTRAINT `chk_agendamento_motivo_cancelamento` CHECK (estado <> 'CANCELADO' OR (motivoCancelamento IS NOT NULL AND btrim(motivoCancelamento) <> ''))
);

CREATE TABLE `Atendimento` (
  `id` uuid PRIMARY KEY NOT NULL,
  `inicio` timestamptz NOT NULL,
  `duracaoMinutos` int,
  `tipo` ENUM ('PRESENCIAL', 'REMOTO') NOT NULL,
  `situacao` ENUM ('EM_ANDAMENTO', 'CONCLUIDO', 'CANCELADO') NOT NULL,
  `motivoCancelamento` varchar(500),
  `agendamentoId` uuid UNIQUE NOT NULL,
  CONSTRAINT `chk_atendimento_duracao_positiva` CHECK (duracaoMinutos IS NULL OR duracaoMinutos > 0),
  CONSTRAINT `chk_atendimento_motivo_cancelamento` CHECK (situacao <> 'CANCELADO' OR (motivoCancelamento IS NOT NULL AND btrim(motivoCancelamento) <> ''))
);

CREATE TABLE `ItemHistorico` (
  `id` uuid PRIMARY KEY NOT NULL,
  `dataHora` timestamptz NOT NULL,
  `evento` varchar(100) NOT NULL,
  `descricaoConceitual` text NOT NULL,
  `atendimentoId` uuid NOT NULL
);

CREATE TABLE `Notificacao` (
  `id` uuid PRIMARY KEY NOT NULL,
  `titulo` varchar(150) NOT NULL,
  `mensagem` text NOT NULL,
  `canal` ENUM ('EMAIL', 'PUSH') NOT NULL,
  `situacao` ENUM ('AGENDADA', 'ENVIADA', 'FALHA') NOT NULL,
  `envioPrevisto` timestamptz NOT NULL,
  `enviadaEm` timestamptz,
  `motivoFalha` varchar(500),
  `usuarioId` uuid NOT NULL
);

ALTER TABLE `Usuario` COMMENT = 'Superclasse abstrata no domínio. Inativação e bloqueio substituem a exclusão física.';

ALTER TABLE `ClientePaciente` COMMENT = 'A situação cadastral é administrativa e não substitui os controles de acesso em Usuario.';

ALTER TABLE `RegistroAuditoria` COMMENT = 'Registro histórico; não utilizar exclusão física.';

ALTER TABLE `VinculoProfissional` COMMENT = 'Classe associativa temporal. Encerrar com dataFim e ativo=false; não excluir o histórico.';

ALTER TABLE `Disponibilidade` COMMENT = 'Composição com Psicologo. Horário validado por chk_disponibilidade_horario.';

ALTER TABLE `Agendamento` COMMENT = 'Período e cancelamento possuem CHECK; a ausência de sobreposição exige controle transacional entre registros.';

ALTER TABLE `Atendimento` COMMENT = 'O UNIQUE em agendamentoId implementa 0..1 Atendimento por Agendamento. Duração e cancelamento possuem CHECK.';

ALTER TABLE `ItemHistorico` COMMENT = 'Composição com Atendimento. Conteúdo exclusivamente conceitual; dados clínicos reais são proibidos.';

ALTER TABLE `Notificacao` COMMENT = 'Pode destinar-se a qualquer especialização de Usuario sem depender de outros pacotes.';

ALTER TABLE `Administrador` ADD CONSTRAINT `fk_administrador_usuario` FOREIGN KEY (`id`) REFERENCES `Usuario` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE `Psicologo` ADD CONSTRAINT `fk_psicologo_usuario` FOREIGN KEY (`id`) REFERENCES `Usuario` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE `ClientePaciente` ADD CONSTRAINT `fk_cliente_paciente_usuario` FOREIGN KEY (`id`) REFERENCES `Usuario` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE `UsuarioPerfil` ADD CONSTRAINT `fk_usuario_perfil_usuario` FOREIGN KEY (`usuarioId`) REFERENCES `Usuario` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE `UsuarioPerfil` ADD CONSTRAINT `fk_usuario_perfil_perfil` FOREIGN KEY (`perfilId`) REFERENCES `Perfil` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE `PerfilPermissao` ADD CONSTRAINT `fk_perfil_permissao_perfil` FOREIGN KEY (`perfilId`) REFERENCES `Perfil` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE `PerfilPermissao` ADD CONSTRAINT `fk_perfil_permissao_permissao` FOREIGN KEY (`permissaoId`) REFERENCES `Permissao` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE `RegistroAuditoria` ADD CONSTRAINT `fk_registro_auditoria_usuario` FOREIGN KEY (`usuarioId`) REFERENCES `Usuario` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE `PsicologoAbordagem` ADD CONSTRAINT `fk_psicologo_abordagem_psicologo` FOREIGN KEY (`psicologoId`) REFERENCES `Psicologo` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE `PsicologoAbordagem` ADD CONSTRAINT `fk_psicologo_abordagem_abordagem` FOREIGN KEY (`abordagemId`) REFERENCES `Abordagem` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE `PsicologoAreaAtuacao` ADD CONSTRAINT `fk_psicologo_area_psicologo` FOREIGN KEY (`psicologoId`) REFERENCES `Psicologo` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE `PsicologoAreaAtuacao` ADD CONSTRAINT `fk_psicologo_area_area` FOREIGN KEY (`areaAtuacaoId`) REFERENCES `AreaAtuacao` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE `VinculoProfissional` ADD CONSTRAINT `fk_vinculo_cliente` FOREIGN KEY (`clientePacienteId`) REFERENCES `ClientePaciente` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE `VinculoProfissional` ADD CONSTRAINT `fk_vinculo_psicologo` FOREIGN KEY (`psicologoId`) REFERENCES `Psicologo` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE `Disponibilidade` ADD CONSTRAINT `fk_disponibilidade_psicologo` FOREIGN KEY (`psicologoId`) REFERENCES `Psicologo` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE `Agendamento` ADD CONSTRAINT `fk_agendamento_psicologo` FOREIGN KEY (`psicologoId`) REFERENCES `Psicologo` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE `Agendamento` ADD CONSTRAINT `fk_agendamento_cliente` FOREIGN KEY (`clientePacienteId`) REFERENCES `ClientePaciente` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE `Atendimento` ADD CONSTRAINT `fk_atendimento_agendamento` FOREIGN KEY (`agendamentoId`) REFERENCES `Agendamento` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE `ItemHistorico` ADD CONSTRAINT `fk_item_historico_atendimento` FOREIGN KEY (`atendimentoId`) REFERENCES `Atendimento` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE `Notificacao` ADD CONSTRAINT `fk_notificacao_usuario` FOREIGN KEY (`usuarioId`) REFERENCES `Usuario` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT;
