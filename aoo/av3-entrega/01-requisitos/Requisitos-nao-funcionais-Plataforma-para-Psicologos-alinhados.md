# Catálogo de requisitos não funcionais
## Plataforma para Psicólogos

**Etapa 2 | Entrega 2/7 | Versão 1.1 | Alinhado aos artefatos estabilizados**

## 1. Finalidade e aplicação

Este catálogo estabelece 24 requisitos de qualidade, segurança e operação para a Plataforma para Psicólogos. Cada requisito possui critério de aceitação, método de verificação, prioridade e vínculo com os requisitos funcionais. Os critérios orientam a modelagem e a avaliação de uma futura implementação.

O produto contempla **Administrador, Psicólogo, Atendente via RBAC e Cliente/paciente com conta própria**, cadastros, vínculos, agenda, atendimento conceitual e Central de Notificações Multicanal. Atendente é uma interface de uma conta concreta `Administrador` com perfil RBAC restrito, não uma nova especialização. Serviços Externos limita-se à integração técnica de e-mail e push por inversão de dependência; a Aplicação seleciona o contrato Strategy pelo enum, sem dependência do domínio para Infraestrutura. Os dados do trabalho são fictícios; prontuário clínico real, financeiro e teleatendimento integrado permanecem fora do escopo.

## 2. Convenções e condições de verificação

**Alta** indica requisito necessário à proteção dos dados ou à execução consistente dos fluxos essenciais. **Média** indica requisito de apoio à operação e evolução. Todos os requisitos integram o catálogo, independentemente da prioridade.

RF identifica o catálogo funcional; GL e RGL identificam termos e regras do glossário. O campo Origem e vínculos indica o comportamento ou a regra que motiva o RNF. Citações entre RNFs representam critérios complementares, não uma ordem de implementação.

Os limites numéricos de desempenho, recuperação, disponibilidade e capacidade são metas propostas para aprovação do grupo, ainda sem medição de uma solução implementada. O ensaio deverá registrar processador, memória, persistência, sistema operacional, versões, rede e configuração para permitir reprodução; os resultados valem para o ambiente registrado.

Na fase de modelagem, a verificação consiste em inspeção de restrições, responsabilidades, contratos e cenários. Testes de carga, navegação, recuperação e segurança serão executados quando houver implementação. A existência deste catálogo não comprova atendimento aos critérios.

**P95** representa o tempo abaixo do qual se encontram 95% das observações. A carga de referência usa dados fictícios nas quantidades de RNF-018. Ensaios de desempenho excluem o aquecimento inicial de 2 minutos e devem registrar todos os erros e tempos, sem descartar respostas lentas.

## 3. Segurança de credenciais e acesso

### RNF-001 — Proteção das senhas
**Requisito:** A senha persistida deverá ser representada exclusivamente por `Usuario.senhaHash` (`varchar(255) NOT NULL`), com hash não reversível, salt individual e função própria para derivação de senha. A senha original não deverá integrar entidades persistidas, respostas ou registros de auditoria.

**Métrica e aceitação:** Zero senhas em texto simples ou em formato reversível; duas contas com a mesma senha produzem valores protegidos distintos.  
**Verificação:** Inspecionar atributos do modelo e persistência; na implementação, cadastrar duas contas com a mesma senha e examinar armazenamento, respostas e logs.  
**Origem e vínculos:** RF-001; RF-003; RF-004; RF-017; RGL-01; `Usuario.senhaHash`.  
**Prioridade:** Alta

### RNF-002 — Menor privilégio na autorização
**Requisito:** Toda operação protegida deverá aplicar perfil, permissão, conta ativa e desbloqueada e alcance de dados no servidor ou camada responsável pelo domínio, inclusive quando a interface for contornada. A ausência de concessão deverá resultar em negação.

**Métrica e aceitação:** 100% dos cenários sem permissão são recusados sem leitura ou alteração indevida; conta nova não recebe permissões implicitamente.  
**Verificação:** Executar matriz de testes com Administrador, Psicólogo, Atendente, Cliente/paciente e conta sem perfil, incluindo chamadas diretas e identificadores de registros alheios.  
**Origem e vínculos:** RF-003; RF-009 a RF-015; RGL-01 a RGL-03; RBAC.  
**Prioridade:** Alta

### RNF-003 — Isolamento das informações profissionais
**Requisito:** A autorização deverá impedir que o papel administrativo ou o vínculo com um cliente/paciente libere automaticamente atendimentos ou itens de `ItemHistorico` de outros psicólogos.

**Métrica e aceitação:** Zero itens de histórico expostos ao Administrador por seu papel; zero registros de outro profissional acessados sem autorização específica do domínio.  
**Verificação:** Criar dois psicólogos ligados ao mesmo cliente fictício e testar leitura de registros próprios e alheios; repetir com conta administrativa e de Atendente.  
**Origem e vínculos:** RF-015; RF-023; RF-025; RF-043; RF-045; RGL-02; RGL-03.  
**Prioridade:** Alta

## 4. Segurança de sessão e comunicação

### RNF-004 — Efeito do bloqueio e da revogação
**Requisito:** O bloqueio de conta com `motivoBloqueio` registrado ou a retirada de perfil ou permissão deverá valer na primeira operação protegida iniciada após a confirmação da alteração, inclusive em sessão já aberta.

**Métrica e aceitação:** 100% das novas operações posteriores à confirmação são negadas quando dependiam do acesso removido; zero gravações autorizadas com permissão obsoleta nesses cenários.  
**Verificação:** Abrir duas sessões; bloquear ou revogar em uma e executar a operação protegida na outra. Operações já em curso são avaliadas separadamente no controle transacional.  
**Origem e vínculos:** RF-010; RF-012; RF-014; RF-015.  
**Prioridade:** Alta

### RNF-005 — Proteção da comunicação
**Requisito:** Na implantação web, credenciais e demais dados de sessão deverão trafegar somente em canal HTTPS com certificado válido; o transporte não deverá permitir operações autenticadas por HTTP.

**Métrica e aceitação:** 100% dos acessos autenticados usam HTTPS; zero credenciais ou identificadores de sessão enviados por HTTP.  
**Verificação:** Inspecionar configuração e tráfego de autenticação e de operação protegida; acessar endereço HTTP e verificar que não processa credenciais.  
**Origem e vínculos:** RF-001; RF-002; RF-015.  
**Prioridade:** Alta

### RNF-006 — Minimização de dados e sigilo de mensagens
**Requisito:** Respostas, mensagens de erro e logs deverão conter apenas dados necessários ao perfil e à finalidade, sem senha, `senhaHash`, token de sessão ou conteúdo de itens de histórico em diagnóstico.

**Métrica e aceitação:** Zero ocorrências desses conteúdos em logs e erros nos cenários testados; respostas de consulta respeitam os campos autorizados.  
**Verificação:** Provocar credencial inválida, acesso negado, falha de gravação, falha de despacho e consulta administrativa; inspecionar respostas e logs com valores fictícios identificáveis.  
**Origem e vínculos:** RF-001; RF-004; RF-016 a RF-018; RF-043; RF-049; RGL-07.  
**Prioridade:** Alta

## 5. Auditabilidade e privacidade

### RNF-007 — Completude da auditoria
**Requisito:** Toda alteração efetivada em contas, perfis, permissões, cadastros, vínculos, agenda, atendimento, itens de histórico e notificações deverá possuir evento com `usuarioId` de um usuário concreto ou de uma conta técnica concreta de Administrador usada pela rotina, data e hora, ação e tipo e identificador da entidade afetada.

**Métrica e aceitação:** 100% das alterações críticas e demais alterações previstas em RF-017 possuem os campos obrigatórios preenchidos; zero senhas ou conteúdo indevido nos eventos.  
**Verificação:** Efetuar ao menos uma alteração de cada categoria, incluindo ativação, bloqueio, concessão de permissão, conclusão de atendimento e resultado de notificação, confrontando eventos com operações confirmadas.  
**Origem e vínculos:** RF-003 a RF-014; RF-017; RF-019 a RF-051 quando houver alteração.  
**Prioridade:** Alta

### RNF-008 — Integridade e ordenação da auditoria
**Requisito:** Eventos de auditoria deverão ser persistidos junto à alteração correspondente, permanecer imutáveis nas operações usuais e registrar instante com fuso ou equivalente UTC e identificador único.

**Métrica e aceitação:** Zero alterações confirmadas sem evento; zero edição ou exclusão de eventos pelos perfis operacionais; todos os eventos distinguíveis e ordenáveis.  
**Verificação:** Simular falha ao salvar evento e exigir reversão da alteração; testar tentativas de editar ou excluir; conferir identificadores e instantes de eventos simultâneos.  
**Origem e vínculos:** RF-017; RF-018; RGL-07.  
**Prioridade:** Alta

### RNF-009 — Uso exclusivo de dados fictícios
**Requisito:** Exemplos, massa de teste, capturas, itens de histórico e notificações do dossiê deverão usar dados inventados e identificados como fictícios, sem conteúdo de pessoas reais ou dados clínicos reais.

**Métrica e aceitação:** 100% das massas e evidências possuem origem fictícia declarada; zero dados reais de clientes/pacientes na entrega.  
**Verificação:** Revisar os artefatos e o processo de geração da massa; conferir que não houve importação de bases reais nem reprodução de relatos clínicos identificáveis.  
**Origem e vínculos:** RF-024; RF-042; RF-044; RF-046 a RF-051; RGL-04.  
**Prioridade:** Alta

## 6. Confiabilidade e consistência

### RNF-010 — Atomicidade das operações
**Requisito:** Cada operação de alteração deverá confirmar todas as suas mudanças relacionadas ou não confirmar nenhuma, incluindo atendimento com seu primeiro item e situação `REALIZADO`, além da gravação do resultado de notificação com sua auditoria. Se o canal já tiver confirmado um envio externo e a gravação local falhar, deverá ocorrer reconciliação operacional, sem presumir rollback da mensagem externa.

**Métrica e aceitação:** Zero estados parciais nas gravações locais após falha simulada; zero atendimento concluído sem item; zero notificação `ENVIADA` sem `enviadaEm` ou `FALHA` sem `motivoFalha` não vazio; zero notificação `FALHA` com `enviadaEm` preenchido; 100% das divergências entre canal e persistência encaminhadas à reconciliação.  
**Verificação:** Injetar falha entre gravações de RF-042/RF-044/RF-041 e RF-047/RF-048 ou RF-049, e entre resultado e auditoria; simular também confirmação externa seguida de falha local e verificar reconciliação, sem exigir desfazer o envio externo.  
**Origem e vínculos:** RF-017; RF-039; RF-041; RF-042; RF-044; RF-047 a RF-049.  
**Prioridade:** Alta

### RNF-011 — Consistência sob concorrência
**Requisito:** A validação e a reserva de horário deverão impedir sobreposição para o mesmo psicólogo ou para o mesmo cliente/paciente sob concorrência. O despacho deverá impedir resultados duplicados ou contraditórios para a mesma `Notificacao.id`.

**Métrica e aceitação:** Em 20 tentativas simultâneas para o mesmo intervalo, no máximo uma reserva conflitante é confirmada; as demais tentativas conflitantes são recusadas sem criar ou alterar reservas. Em 20 despachos concorrentes da mesma notificação `AGENDADA`, no máximo um resultado terminal é gravado e os demais não alteram esse resultado.  
**Verificação:** Repetir dez rodadas de concorrência para conflitos de profissional e de cliente, combinando agendamento comum e reagendamento, além de despachos por `CanalEmail` e `CanalPush`; verificar recusas, reservas e estados das notificações ao fim de cada rodada.  
**Origem e vínculos:** RF-033; RF-035; RF-039; RF-047 a RF-049; RGL-05.  
**Prioridade:** Alta

### RNF-012 — Integridade dos relacionamentos
**Requisito:** A persistência deverá preservar referências entre conta, psicólogo, cliente/paciente, vínculo, agendamento, atendimento, itens de histórico e notificações, respeitando as situações do domínio.

**Métrica e aceitação:** Zero referências órfãs; zero pares profissional e cliente com vínculo ativo duplicado; no máximo um atendimento por agendamento; toda notificação com um destinatário Usuario válido.  
**Verificação:** Revisar restrições do modelo relacional e executar inserções ou alterações inválidas; confirmar preservação histórica após inativação e encerramento de vínculo.  
**Origem e vínculos:** RF-019; RF-027; RF-029; RF-031; RF-035; RF-042; RF-046.  
**Prioridade:** Alta

## 7. Recuperação e operação

### RNF-013 — Recuperação por cópia de segurança
**Requisito:** Uma futura implantação deverá permitir restaurar dados persistidos e auditoria a partir de cópia protegida, preservando as restrições de acesso.

**Métrica e aceitação:** RPO de até 24 horas e RTO de até 4 horas no ambiente de homologação; restauração sem referências órfãs. RPO é perda máxima de tempo de dados e RTO é prazo de recuperação.  
**Verificação:** Simular perda de uma base fictícia e restaurar cópia em ambiente isolado; registrar idade da cópia, início e término e conferir integridade e permissões.  
**Origem e vínculos:** RF-017; RF-019 a RF-051; RNF-012.  
**Prioridade:** Alta

### RNF-014 — Disponibilidade operacional
**Requisito:** A futura implantação deverá atingir disponibilidade mensal de 99% na janela de serviço proposta de 8h às 20h, de segunda a sexta, no fuso America/Sao_Paulo.

**Métrica e aceitação:** Disponibilidade = minutos aptos a autenticar e consultar agenda divididos pelos minutos da janela, multiplicados por 100; manutenção dentro da janela conta como indisponibilidade.  
**Verificação:** Realizar sondagem a cada minuto com conta sintética autorizada e consolidar um mês; intervalo sem medição conta como indisponível até esclarecimento.  
**Origem e vínculos:** RF-001; RF-036.  
**Prioridade:** Média

### RNF-015 — Tratamento de falhas operacionais
**Requisito:** Em falha de persistência, canal de notificação ou indisponibilidade temporária, o sistema deverá preservar o estado consistente e apresentar erro compreensível sem confirmar sucesso indevido.

**Métrica e aceitação:** 100% das falhas simuladas produzem indicação de insucesso; zero respostas de sucesso com alteração não confirmada e zero detalhes técnicos sensíveis exibidos.  
**Verificação:** Interromper persistência durante cadastro, agendamento e atendimento e simular falha dos canais; verificar mensagem, estado final, `motivoFalha` quando aplicável e evidência técnica sem dados restritos.  
**Origem e vínculos:** RF-003; RF-024; RF-035; RF-042; RF-047 a RF-049; RNF-010.  
**Prioridade:** Alta

## 8. Desempenho e capacidade

### RNF-016 — Tempo de resposta das consultas
**Requisito:** As consultas de agenda, histórico de atendimentos, auditoria e notificações deverão responder em até 2 segundos no percentil 95 sob a carga de referência definida neste catálogo.

**Métrica e aceitação:** P95 de até 2 s para cada consulta, do envio da requisição ao recebimento completo; ao menos 200 amostras por consulta após aquecimento.  
**Verificação:** Executar ensaio de 15 minutos com 20 usuários simultâneos e rede controlada; separar tempos por consulta, erros e ambiente para não ocultar gargalos.  
**Origem e vínculos:** RF-018; RF-036; RF-045; RF-050; RF-051.  
**Prioridade:** Alta

### RNF-017 — Tempo de confirmação das alterações
**Requisito:** Alterações administrativas, de agenda, de atendimento e de notificações deverão apresentar confirmação ou recusa em até 3 segundos no percentil 95 sob a carga de referência.

**Métrica e aceitação:** P95 de até 3 s para cada grupo de operação; taxa de erro técnico de até 1% no ensaio. Recusas válidas por regra do domínio não são erros técnicos.  
**Verificação:** Medir ao menos 200 amostras por grupo em 15 minutos com 20 usuários simultâneos, incluindo auditoria e transação; registrar recusas separadamente.  
**Origem e vínculos:** RF-003; RF-014; RF-029; RF-035; RF-042; RF-046 a RF-049.  
**Prioridade:** Alta

### RNF-018 — Capacidade do conjunto de referência
**Requisito:** O sistema deverá manter os critérios de consulta e de alteração com a base e a concorrência de referência, sem truncar registros ou perder resultados entre páginas.

**Métrica e aceitação:** Suportar 100 psicólogos, 5.000 clientes/pacientes, 50.000 agendamentos, 20.000 atendimentos, 2.000 notificações e 100.000 eventos de auditoria; 20 usuários simultâneos.  
**Verificação:** Popular base fictícia nessas quantidades, executar RNF-016 e RNF-017 e conferir totais, ordenação estável e navegação pelos resultados.  
**Origem e vínculos:** RF-016; RF-018; RF-036; RF-045; RF-051; RNF-016; RNF-017.  
**Prioridade:** Alta

## 9. Compatibilidade e estrutura interna

### RNF-019 — Compatibilidade de uso web
**Requisito:** A interface web deverá oferecer os fluxos essenciais de autenticação, agenda, atendimento e notificações nas duas versões estáveis mais recentes de Chrome, Edge e Firefox na data da homologação.

**Métrica e aceitação:** 100% dos fluxos selecionados aprovados em cada combinação de navegador e versão; sem corte que impeça ação em larguras de 1366 e 1920 pixels.  
**Verificação:** Registrar versões e sistema operacional; executar o mesmo roteiro em cada navegador, incluindo mensagens, formulários e consultas.  
**Origem e vínculos:** RF-001; RF-035 a RF-051.  
**Prioridade:** Média

### RNF-020 — Integração entre módulos e canais
**Requisito:** Os módulos internos deverão compartilhar identificadores e convenções de data, situação e erro, sem duplicar identidades. A Aplicação selecionará o contrato `CanalNotificacao` compatível com `Notificacao.canal`, enquanto Serviços Externos isolará provedores por inversão de dependência, sem dependência do domínio em fornecedores ou na Infraestrutura.

**Métrica e aceitação:** 100% das interações internas usam identificadores compatíveis e situações estabilizadas; zero cadastro duplicado e zero dependência do domínio em API proprietária de canal.  
**Verificação:** Revisar contratos e dependências dos pacotes; percorrer cadastro, vínculo, agendamento, atendimento e notificação com as mesmas identidades fictícias e substitutos dos canais.  
**Origem e vínculos:** RF-019; RF-024; RF-029; RF-035; RF-042; RF-045 a RF-051; `diagrama_pacotes.puml`.  
**Prioridade:** Alta

### RNF-021 — Testabilidade e separação de responsabilidades
**Requisito:** As regras de autorização, agenda e notificações deverão ser isoladas de detalhes de interface, persistência e canais externos, permitindo verificação independente.

**Métrica e aceitação:** 100% dos cenários de vínculo, conflito de horário e despacho podem ser executados com substitutos controlados de interface, persistência e `CanalNotificacao`.  
**Verificação:** Revisar responsabilidades e dependências nos modelos; na implementação, executar testes sem navegador, sem base de produção e sem serviços reais de e-mail ou push.  
**Origem e vínculos:** RF-015; RF-029; RF-035; RF-039; RF-047 a RF-049.  
**Prioridade:** Alta

## 10. Evolução e facilidade de uso

### RNF-022 — Manutenibilidade e rastreabilidade
**Requisito:** Os elementos que realizam os RFs e os RNFs deverão possuir identificação estável e associação documentada com os requisitos correspondentes.

**Métrica e aceitação:** 100% dos RFs e RNFs vinculados a pelo menos um elemento de projeto e um cenário de verificação quando esses artefatos forem elaborados; zero identificadores duplicados.  
**Verificação:** Conferir a matriz do dossiê em cada versão; simular mudança de uma regra e localizar os casos, classes, interações e verificações afetados.  
**Origem e vínculos:** RF-001 a RF-051; RNF-001 a RNF-024.  
**Prioridade:** Média

### RNF-023 — Flexibilidade das configurações operacionais
**Requisito:** Parâmetros de ambiente, conexão com persistência, expiração de sessão, execução de cópia de segurança e configuração dos canais de e-mail e push deverão ser configuráveis sem alterar código do domínio; credenciais não deverão estar embutidas nele.

**Métrica e aceitação:** 100% desses parâmetros alteráveis por configuração controlada; zero segredo fixado em código ou exemplos do dossiê. Alterar configuração não poderá ampliar permissões do domínio.  
**Verificação:** Inspecionar modelo de configuração; em homologação, modificar parâmetro de sessão, destino de cópia e adaptador de canal e verificar comportamento, autorização e execução sem recompilar o domínio.  
**Origem e vínculos:** RF-001; RF-015; RF-047; RNF-005; RNF-013.  
**Prioridade:** Média

### RNF-024 — Clareza e operação por teclado
**Requisito:** Autenticação, cadastro de cliente/paciente, agendamento e agendamento de notificação deverão apresentar campos identificados, erros associados ao campo ou operação e navegação por teclado sem bloqueio de foco.

**Métrica e aceitação:** 100% dos controles desses fluxos acessíveis por teclado com foco visível; pelo menos 4 de 5 participantes concluem cada roteiro sem auxílio em até 5 minutos.  
**Verificação:** Inspecionar protótipos e, na implementação, testar teclado; aplicar roteiros com participantes representativos das interfaces envolvidas e registrar tempo e dificuldades.  
**Origem e vínculos:** RF-001; RF-024; RF-035; RF-046.  
**Prioridade:** Média

## 11. Decisões e registro da verificação

| Código | Decisão |
|---|---|
| DEC-RNF-01 | A modelagem de senha adota somente `Usuario.senhaHash varchar(255) NOT NULL`, acompanhado dos parâmetros necessários à sua verificação. O algoritmo e seu custo deverão ser definidos e validados na implementação. O valor original recebido na autenticação não integra o estado persistente do domínio. |
| DEC-RNF-02 | A proteção dos dados é aplicada por perfil, permissão, vínculo e alcance profissional. A configuração administrativa não remove as restrições de conteúdo profissional. A auditoria contém metadados e não copia itens de histórico ou segredos. |
| DEC-RNF-03 | A auditabilidade integra a confirmação das alterações. Se o evento obrigatório não puder ser persistido, a operação não deverá ser confirmada. A consulta de auditoria não constitui autorização para editar eventos. |
| DEC-RNF-04 | Serviços Externos abrange somente a integração técnica de provedores de e-mail e push por inversão de dependência. A Aplicação seleciona o contrato Strategy pelo enum; os tipos comportamentais estabilizados permanecem em Inovação, sem dependência do domínio para Infraestrutura. Não se criam integrações de prontuário clínico, financeiro, teleatendimento, agenda externa ou outros serviços. |
| DEC-RNF-05 | As metas de qualidade deverão ser revisadas pelo grupo antes da consolidação do projeto. Qualquer mudança deve gerar nova versão deste catálogo e atualização das relações com RFs, projeto e cenários de verificação. |

## 12. Evidências esperadas

Para cada RNF, o registro de avaliação deverá conter identificador e versão, cenário executado, ambiente, massa fictícia, passos, resultado esperado e observado, evidência anexada ou vinculada, responsável e parecer do revisor. O resultado deverá indicar atendido, não atendido ou não executado.

Nesta versão, os procedimentos de verificação estão especificados e aguardam execução na etapa aplicável. Diagramas, restrições do modelo e contratos documentam a inspeção da modelagem; relatórios de teste e capturas documentam a verificação da implementação. Nenhum resultado de execução é presumido.

