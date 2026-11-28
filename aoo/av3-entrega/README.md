# AV3 — Plataforma para Psicólogos

Repositório organizado dos artefatos produzidos para a AV3 de Modelagem Orientada a Objetos. A solução contém sete módulos de domínio e adota **Central de Notificações Multicanal** como inovação. Todos os exemplos utilizam dados fictícios.

## Fontes atuais e estáveis

| Assunto | Fonte editável | Exportação/documentação |
|---|---|---|
| Requisitos funcionais | [RF Markdown](01-requisitos/Requisitos-funcionais-Plataforma-para-Psicologos-alinhados.md) | [RF PDF](01-requisitos/Requisitos-funcionais-Plataforma-para-Psicologos-alinhados.pdf) |
| Requisitos não funcionais | [RNF Markdown](01-requisitos/Requisitos-nao-funcionais-Plataforma-para-Psicologos-alinhados.md) | [RNF PDF](01-requisitos/Requisitos-nao-funcionais-Plataforma-para-Psicologos-alinhados.pdf) |
| Arquitetura de pacotes | [PlantUML](02-arquitetura/diagrama_pacotes.puml) e [draw.io](02-arquitetura/diagrama_pacotes_lucidchart.drawio) | [PNG](02-arquitetura/diagrama_pacotes.png) e [SVG](02-arquitetura/diagrama_pacotes.svg) |
| Classes de domínio | [PlantUML](03-dominio/classes/diagrama_classes_dominio.puml) | [PNG](03-dominio/classes/diagrama_classes_dominio.png), [SVG](03-dominio/classes/diagrama_classes_dominio.svg) e [explicação](03-dominio/classes/modelo_dominio.md) |
| Objetos — snapshot | [PlantUML](03-dominio/objetos/diagrama_objetos.puml) | [PNG 300 DPI](03-dominio/objetos/diagrama_objetos.png) e [explicação](03-dominio/objetos/diagrama_objetos.md) |
| DER lógico | [DBML](04-persistencia/der_logico.dbml) | [PDF](04-persistencia/visual/DER_logico.pdf), [PNG](04-persistencia/visual/DER_logico.png) e [SVG](04-persistencia/visual/DER_Logico.svg) |
| DDL consolidado | [PostgreSQL](04-persistencia/DER_logico_postgresql.sql) | Script com 19 tabelas, 20 FKs, oito UNIQUE e cinco CHECK |
| Dicionário de dados | [documentacao_persistencia.md](04-persistencia/documentacao_persistencia.md) | 19 tabelas e 84 colunas, agrupadas por módulo |
| Matriz ORM | [matriz_transformacao_orm.md](04-persistencia/matriz_transformacao_orm.md) | [PDF](04-persistencia/matriz_transformacao_orm.pdf) |

## Organização das pastas

| Pasta | Conteúdo |
|---|---|
| `00-guia` | Cópia do enunciado `AV3-AOO.pdf`. |
| `01-requisitos` | Catálogos alinhados de 51 RFs e 24 RNFs, em Markdown e PDF. |
| `02-arquitetura` | Diagrama de pacotes em PlantUML, draw.io, PNG e SVG. |
| `03-dominio/classes` | Classes de domínio, justificativas e recortes ampliados por pacote. |
| `03-dominio/objetos` | Snapshot UML 2.x com 18 instâncias e explicação do cenário. |
| `04-persistencia` | DBML, DDL PostgreSQL, dicionário, mapeamento ORM e visuais do DER. |
| `05-qualidade-e-processo` | Espaço reservado para normas, qualidade, rastreabilidade e autoavaliação. |
| `06-dossie` | Espaço reservado para o documento único final e o relatório de integrantes. |
| `07-pitch` | Espaço reservado para roteiro, vídeo e evidências da apresentação. |
| `99-historico` | Versões anteriores preservadas somente para comparação; não são fontes atuais. |

## Situação perante o enunciado

### Já produzido

- Catálogos RF e RNF com prioridades, critérios e métodos de verificação;
- Catálogo reservado de 26 casos de uso relacionados;
- Diagrama de classes com operações, tipos, associações e multiplicidades;
- Diagrama de objetos com notação `instancia : Classe`;
- Diagrama de pacotes e dependências;
- DER lógico, DDL PostgreSQL, dicionário e mapeamento bidirecional ORM;
- Arquivos editáveis e exportações legíveis;
- Revisões de consistência e restrições de segurança e privacidade.

### Pendente ou a consolidar

- Visão completa, glossário, stakeholders e regras de negócio identificadas como RN;
- Diagrama e especificações textuais completas de casos de uso;
- Diagramas de sequência, comunicação, atividades e máquina de estados;
- Diagramas de componentes e implantação;
- Matriz de rastreabilidade da AV3 entre requisito, CU, classe, interação, persistência, qualidade e teste — a matriz ORM não substitui essa matriz;
- Plano ISO/IEC 25010, aplicação das demais normas e autoavaliação ISO 12207/330xx;
- Dossiê único, conclusão, referências, anexos e relatório nominal de participação dos integrantes;
- Roteiro e vídeo-pitch com pelo menos dois alunos falando;
- Registro formal do histórico de versões do repositório.

## Uso dos artefatos

- PlantUML: manter os arquivos `.puml` junto às exportações correspondentes.
- DER: abrir `der_logico.dbml` no dbdiagram.io.
- Banco de referência: PostgreSQL, usando somente `DER_logico_postgresql.sql`.
- `DER_logico.sql`, localizado em `99-historico`, não deve ser utilizado para implantação.
- O PDF de requisitos alinhado e a matriz ORM em PDF são as versões que devem ser levadas ao dossiê.

A presença destas pastas não declara conclusão integral da AV3. Os pontos pendentes devem ser produzidos e revisados em coerência com as fontes atuais antes da entrega final.
