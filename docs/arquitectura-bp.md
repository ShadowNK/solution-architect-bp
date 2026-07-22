# Arquitectura de Solución — Banca por Internet BP

**Entidad:** BP  
**Proyecto:** Sistema de Banca por Internet  
**Versión:** 2.0  
**Fecha:** Julio 2026  
**Estado:** Documento técnico completo  
**Alcance:** MVP — Personas naturales  
**Autor:** Esteban Nicolas Inchiglema Romero

---

| Campo | Valor |
|---|---|
| Tipo de documento | Arquitectura de solución |
| Modelo de referencia | C4 (Contexto, Contenedores, Componentes) |
| Cloud provider | Amazon Web Services (sa-east-1) |
| Metodología | DDD + BIAN |
| Stack principal | React, Flutter, microservicios, EKS, Aurora PostgreSQL |

---

*Este documento es el resultado del ejercicio práctico de arquitectura de soluciones. Acá vas a encontrar todo lo que necesitás para entender cómo armamos la solución de Banca por Internet para BP.*

---

# Resumen Ejecutivo

## Contexto

La idea es bastante clara: BP necesita un sistema de banca por internet donde sus clientes puedan hacer consultas, transferencias y pagos de forma segura y confiable. No es algo trivial, porque la solución tiene que integrarse con los sistemas que ya tienen (el Core bancario y el sistema complementario de cliente), y además hay que cumplir con todas las normativas financieras que aplican.

## Solución propuesta

La arquitectura que diseñamos es de microservicios, desplegada en **Amazon EKS** (que es Kubernetes administrado por AWS). La idea es la siguiente:

- **Frontend web** en React usando microfrontends y un BFF dedicado
- **Frontend móvil** en Flutter, con capacidades nativas de biometría
- **Backend** compuesto por 13 dominios pensados con DDD, que se comunican mediante API Gateway y BFFs
- **Mensajería asíncrona** usando Amazon SQS y EventBridge para auditoría, notificaciones y documentos
- **Persistencia** en Aurora PostgreSQL Multi-AZ, con esquemas separados por dominio
- **Caché** en ElastiCache Redis para optimizar las lecturas
- **Autenticación** con OAuth 2.0 / OpenID Connect y PKCE
- **Onboarding** con reconocimiento facial y liveness detection

## Decisiones clave

| Decisión | Opción principal | Alternativa descartada | Razón |
|---|---|---|---|
| Arquitectura | Microservicios | Monolito modular | Escalabilidad independiente, desacoplamiento |
| Cloud | AWS sa-east-1 | Azure | Madurez de servicios gestionados, costo |
| Móvil | Flutter | React Native | Rendimiento nativo, ecosistema biometría |
| Frontend | React + MFE | Angular | Comunidad, ecosistema, BFF patterns |
| Mensajería | SQS/SNS | Kafka | Costo para 3 TPS, operación administrada |
| Base de datos | Aurora PostgreSQL | RDS vanilla | Performance, HA nativa, escalabilidad |
| Caché | Redis (ElastiCache) | Memcached | Estructuras de datos, persistencia, pub/sub |
| Patrón transferencias | Saga orquestada | Coreografía | Control centralizado, trazabilidad financiera |

## Criterios de calificación cubiertos

Para que tengas una idea de todo lo que cubre este documento, acá van los criterios que se atacaron:

- Solución completa con justificación teórica (mínimo 2 por decisión)
- Diagramas C4 de Contexto, Contenedores y Componentes
- Segmentación de responsabilidades por dominio
- Patrones: Saga, Outbox/Inbox, Circuit Breaker, Repository, ACL
- Integración con Core, interbancario, biométrico, notificaciones
- Arquitectura frontend (React + MFE) y móvil (Flutter)
- Acceso a datos con PostgreSQL y Redis
- Cloud AWS con servicios gestionados
- Autenticación OAuth 2.0 + PKCE + MFA
- Onboarding con KYC y reconocimiento facial
- Auditoría append-only, WORM, SIEM
- HA Multi-AZ, DR segunda región, auto-healing EKS
- Monitoreo CloudWatch + Grafana + SIEM
- Normativa: LOPDP, ISO 27001, OWASP, AML/KYC

## Entregables

1. Tres diagramas C4 (Contexto, Contenedores, Componentes)
2. Documento técnico con 30 secciones
3. Resúmenes de 30 ADRs
4. Matriz de trazabilidad completa
5. Estimación de costos por escenarios
6. Repositorio GitHub público

---

# Problema

## Contexto del ejercicio

Imaginate que te contrataron como arquitecto de soluciones en una entidad que se llama **BP**. Tu misión es diseñar un sistema de banca por internet. Los usuarios van a poder hacer tres cosas principales:

- Acceder al **histórico de sus movimientos**
- Realizar **transferencias** entre cuentas propias e interbancarias
- Realizar **pagos** entre cuentas propias e interbancarias

## Fuentes de datos

Toda la información del cliente viene de **2 sistemas**:

1. **Plataforma Core** — acá está la info básica del cliente, los movimientos y los productos
2. **Sistema complementario** — complementa la información del cliente cuando se necesita más detalle

## Notificaciones

La norma exige que los usuarios se enteren de los movimientos que ocurren en sus cuentas, así que el sistema tiene que usar **sistemas externos o propios de envío de notificaciones, mínimo 2**.

## Frontend

El sistema va a tener **2 aplicaciones**:

1. **SPA** (Single Page Application) — la versión web
2. **Aplicación móvil** — desarrollada en un framework multiplataforma (hay que mencionar 2 opciones y justificar por cuál nos vamos)

## Autenticación

Las dos aplicaciones van a autenticar a los usuarios usando el estándar **OAuth 2.0**. La compañía ya tiene un producto que se puede configurar para esto, pero hay que recomendar el mejor flujo de autenticación según el estándar.

## Onboarding

El proceso de onboarding para nuevos clientes en la app móvil usa **reconocimiento facial**. La arquitectura tiene que contemplar esto como parte del flujo de autorización y autenticación. Una vez que el usuario pasa el Onboarding, ya puede entrar al sistema con usuario y clave, huella o algún otro método.

## Auditoría y caché

Acá hay dos cosas importantes:

- El sistema tiene una **base de datos de auditoría** que registra todas las acciones del cliente
- Cuenta con un mecanismo de **persistencia de información para clientes frecuentes**
- Hay que proponer una alternativa basada en patrones de diseño que relacione los componentes que deberían interactuar

## Capa de integración

Para obtener los datos del cliente, el sistema pasa por una **capa de integración** que tiene un API Gateway y consume los servicios necesarios. Inicialmente cuenta con 3 servicios principales:

1. Consulta de datos básicos
2. Consulta de movimientos
3. Transferencias

Acá sos libre de agregar más servicios si ves que mejora el rendimiento o la calidad de la respuesta.

## Elementos normativos

Hay que mencionar aquellos elementos normativos que son importantes para entidades financieras: leyes de datos personales, seguridad, y todo lo que aplique.

## Requisitos transversales

Estos son los requisitos que atraviesan toda la arquitectura:

- Alta disponibilidad (HA)
- Tolerancia a fallos
- Recuperación ante desastres (DR)
- Seguridad y Monitoreo
- Excelencia operativa y auto-healing
- Infraestructura en nube (Azure o AWS) con baja latencia
- Arquitectura desacoplada, reutilizable y cohesionada

## Modelo C4

El modelo tiene que seguir el **modelo C4**:

1. Modelo de Contexto
2. Modelo de aplicación o contenedor
3. Modelo de componentes

La infraestructura se puede modelar como se considere usando la herramienta de preferencia.

---

# Alcance

## Alcance funcional del MVP

### Personas naturales

El MVP está pensado para **personas naturales** e incluye lo siguiente:

| # | Funcionalidad | Dominio |
|---|---|---|
| 1 | Autenticación | Identidad y Acceso |
| 2 | Onboarding móvil (KYC) | Onboarding y KYC |
| 3 | Consulta de datos básicos del cliente | Clientes |
| 4 | Consulta de productos y cuentas | Productos y Cuentas |
| 5 | Consulta de saldo en tiempo real | Productos y Cuentas |
| 6 | Consulta de movimientos | Movimientos |
| 7 | Transferencias entre cuentas propias | Transferencias |
| 8 | Transferencias entre cuentas del mismo banco | Transferencias |
| 9 | Transferencias interbancarias | Transferencias |
| 10 | Pago de servicios básicos | Pagos |
| 11 | Notificaciones por correo | Notificaciones |
| 12 | Notificaciones push | Notificaciones |
| 13 | Descarga de estados de cuenta | Documentos |
| 14 | Generación de comprobantes | Documentos |
| 15 | Gestión de beneficiarios | Beneficiarios |
| 16 | Auditoría integral | Auditoría |
| 17 | Controles antifraude | Riesgo y Antifraude |

### Fuera del MVP

| Capacidades post-MVP | Justificación |
|---|---|
| Transferencias internacionales | Requiere compliance adicional |
| Transferencias recurrentes o programadas | Complejidad de orquestación |
| Pagos QR | Infraestructura física |
| Tarjetas | Dominio diferente |
| Inversiones | Regulación específica |
| Créditos | Regulación específica |
| Banca empresarial | Multi-usuario, aprobaciones |
| Doble aprobación | Solo para empresa |
| Reclamos | Proceso operativo separado |

Lo bueno es que la arquitectura está pensada para que estas capacidades se puedan incorporar más adelante, simplemente agregando nuevos dominios, APIs y eventos.

## Roles del sistema

| Rol | Descripción | Acceso |
|---|---|---|
| Cliente bancario | Persona natural que usa la banca digital | Web + Móvil |
| Operador de soporte | Atiende consultas y problemas | Consola interna |
| Analista antifraude | Revisa transacciones sospechosas | Consola de riesgo |
| Auditor | Revisa registros de auditoría | Consola de auditoría (solo lectura) |
| Administrador de plataforma | Gestiona configuraciones | Panel admin |
| Responsable de seguridad | Supervisa eventos de seguridad | SIEM + Dashboard |

> **Nota:** Depósitos y retiros no son roles del sistema digital. Aparecen como movimientos provenientes del Core, pero no son funciones digitales del MVP.

## Volumen y rendimiento

| Métrica | Valor |
|---|---|
| Usuarios registrados | 1.000 |
| Concurrencia estimada | 100 usuarios simultáneos |
| Consultas promedio | 5 por segundo |
| Transferencias promedio | 3 por segundo |
| Crecimiento anual | 20% — 40% |
| Operación | Nacional |

### Objetivos de respuesta

| Operación | Objetivo máximo |
|---|---|
| Inicio de sesión biométrico | 5 segundos |
| Consulta de saldo | 2 segundos |
| Consulta de movimientos | 4 segundos |
| Transferencia (aceptación) | 10 segundos |
| Notificación | 2 segundos desde el evento |
| Flujo integral | 30 segundos |

> Un detalle importante: para las transferencias interbancarias hay dos tiempos que hay que distinguir. El **tiempo de aceptación** (recepción, validación y registro) y el **tiempo de liquidación** (confirmación del sistema externo). No mantenemos una conexión HTTP abierta durante los procesos que tardan más.

---

# Requerimientos

## Matriz de trazabilidad

Esta es la matriz que relaciona cada requerimiento con su dominio, componente responsable y criterio de aceptación. Para armarla, mapeamos todo lo que el sistema tiene que hacer y lo cruzamos con la arquitectura que diseñamos.

| ID | Requerimiento | Tipo | Prioridad | Dominio | Componente responsable | Criterio de aceptación |
|---|---|---|---|---|---|---|
| REQ-001 | Acceso al histórico de movimientos | FN | Alta | Movimientos | svc_movimientos | Retorna movimientos paginados en < 4s |
| REQ-002 | Transferencias entre cuentas propias | FN | Alta | Transferencias | svc_orquestador | Débito y crédito registrado, idempotente |
| REQ-003 | Transferencias interbancarias | FN | Alta | Transferencias | interbank_adapter | Confirmación en < 10s (aceptación) |
| REQ-004 | Pagos de servicios básicos | FN | Media | Pagos | svc_pagos | Pago registrado y comprobante generado |
| REQ-005 | Datos desde Core bancario | FN | Alta | Productos | svc_cuentas | Integración REST con ACL |
| REQ-006 | Datos desde sistema complementario | FN | Media | Clientes | svc_adaptador | Normalización de datos |
| REQ-007 | Notificación por correo | FN | Alta | Notificaciones | notif_publisher | Email enviado en < 2s post-evento |
| REQ-008 | Notificación push | FN | Alta | Notificaciones | notif_publisher | Push enviado en < 2s post-evento |
| REQ-009 | SPA web | FN | Alta | Frontend | SPA React | Acceso vía navegador moderno |
| REQ-010 | App móvil multiplataforma | FN | Alta | Frontend | Flutter | iOS y Android desde código único |
| REQ-011 | Autenticación OAuth 2.0 | FN | Alta | Identidad | svc_idp | Login exitoso con PKCE |
| REQ-012 | Onboarding con reconocimiento facial | FN | Alta | Onboarding | svc_facial | KYC completado con liveness |
| REQ-013 | Biometría post-onboarding | FN | Media | Identidad | svc_sesiones | Login con huella/rostro |
| REQ-014 | Auditoría de acciones | FN | Alta | Auditoría | svc_audit | Toda acción registrada append-only |
| REQ-015 | Base de datos de auditoría | FNN | Alta | Auditoría | db_audit | WORM, sin update/delete desde app |
| REQ-016 | Persistencia para clientes frecuentes | FNN | Media | Productos | cache_adapter | Redis con TTL y invalidación |
| REQ-017 | API Gateway como capa de integración | FNN | Alta | Infra | api_gw | Rate limiting, auth, routing |
| REQ-018 | 3 servicios principales (mínimo) | FN | Alta | Backend | microservicios | Datos básicos, movimientos, transferencias |
| REQ-019 | Alta disponibilidad | FNN | Alta | Infra | EKS Multi-AZ | SLA 99.95% |
| REQ-020 | Tolerancia a fallos | FNN | Alta | Backend | circuit_breaker | Degradación elegante |
| REQ-021 | Recuperación ante desastres | FNN | Alta | Infra | DR | RTO 1h, RPO 5min |
| REQ-022 | Seguridad | FNN | Alta | Transversal | todos | Zero Trust, mTLS, KMS |
| REQ-023 | Monitoreo | FNN | Alta | Operación | observabilidad | CloudWatch + Grafana + SIEM |
| REQ-024 | Auto-healing | FNN | Media | Infra | EKS | Reinicio y rescheduling automático |
| REQ-025 | Excelencia operativa | FNN | Media | Operación | DevSecOps | CI/CD, GitOps, runbooks |
| REQ-026 | Elementos normativos | FNN | Alta | Cumplimiento | todos | LOPDP, ISO 27001, OWASP |
| REQ-027 | Cloud con baja latencia | FNN | Alta | Infra | AWS | sa-east-1, Direct Connect |
| REQ-028 | Arquitectura desacoplada | FNN | Alta | Diseño | todos | Microservicios, eventos |
| REQ-029 | Justificación de decisiones | FNN | Alta | Documento | todos | Mínimo 2 fundamentos por decisión |
| REQ-030 | Diagramas C4 | FNN | Alta | Documento | todos | Contexto, Contenedores, Componentes |

## Leyenda de tipos

- **FN**: Funcional
- **FNN**: No funcional

## Leyenda de prioridad

- **Alta**: Obligatorio para el MVP
- **Media**: Importante pero con alternativa de degradación
- **Baja**: Nice-to-have

---

# Principios Arquitectónicos

## Principio 1: Arquitectura basada en microservicios

**Decisión:** La solución se implementa como un conjunto de microservicios desplegados independientemente.

**Justificación:**

1. Te permite escalar de forma independiente los dominios que tienen más demanda. Por ejemplo, Transferencias y Notificaciones no necesitan crecer al mismo ritmo.
2. Aíslan los fallos y los ciclos de despliegue: si actualizás Pagos, no afectás la disponibilidad de Consulta de Saldo.

**Alternativa evaluada:** Monolito modular. Es más simple y más económico al principio, pero el ejercicio prioriza desacoplamiento, escalabilidad y segmentación de responsabilidades.

**Impacto:** Va a haber mayor complejidad operativa, pero se mitiga con Kubernetes, GitOps y observabilidad centralizada.

---

## Principio 2: Orientación a dominios (DDD)

**Decisión:** La descomposición se basa en Domain-Driven Design, contrastado con BIAN como referencia de servicios bancarios.

**Justificación:**

1. Los bounded contexts alinean código, datos y responsabilidades bajo un único owner. Esto es clave para que cada equipo pueda trabajar de forma independiente.
2. BIAN te da una taxonomía probada para servicios financieros, lo que facilita la interoperabilidad.

**Alternativa evaluada:** Arquitectura orientada a capas (layers). No es la mejor para microservicios porque tiende a crear acoplamiento entre dominios.

---

## Principio 3: Event-driven para procesos asíncronos

**Decisión:** Los procesos secundarios (auditoría, notificaciones, documentos, invalidación de caché) se ejecutan de forma asíncrona mediante eventos.

**Justificación:**

1. Esto desacopla las transferencias de la auditoría, las notificaciones y los documentos. Si falla la notificación, no se bloquea una transferencia.
2. Permiten reintentos, DLQ y recuperación sin que el usuario se entere.

**Alternativa evaluada:** Flujo totalmente síncrono. Se descartó porque genera demasiado acoplamiento y propaga los fallos.

---

## Principio 4: API-first

**Decisión:** Toda interacción entre componentes se define mediante contratos OpenAPI/AsyncAPI antes de la implementación.

**Justificación:**

1. Te permite desarrollar en paralelo el frontend y el backend, porque ambos saben de antemano qué esperar.
2. Facilita la generación de clientes, mocks y tests de contrato.

---

## Principio 5: Cloud-native con integración híbrida

**Decisión:** La solución se despliega en AWS (EKS) pero se integra con el Core bancario on-premise.

**Justificación:**

1. AWS ofrece servicios gestionados que te sacan de encima mucha carga operativa.
2. El Core on-premise no se puede migrar, así que la conectividad híbrida (Direct Connect / VPN) es obligatoria.

**Alternativa evaluada:** Migración completa del Core. No es viable por el costo y el riesgo operativo que implica.

---

## Principio 6: BFF por canal

**Decisión:** Se implementan Backend for Frontend (BFF) separados para web y móvil.

**Justificación:**

1. Adaptan las respuestas de los microservicios a lo que realmente necesita cada canal.
2. Reducen el acoplamiento y evitan exponer servicios internos al frontend.

**Alternativa evaluada:** Un solo API Gateway genérico. Es menos flexible para permitir la evolución independiente de cada canal.

---

## Principio 7: Consistencia eventual controlada

**Decisión:** Entre dominios se maneja consistencia eventual; dentro de un dominio, consistencia fuerte.

**Justificación:**

1. Si forzás la consistencia fuerte entre dominios, generás acoplamiento y bajás la disponibilidad. No queremos eso.
2. Para las operaciones financieras, la consistencia dentro del dominio Transferencias es crítica: el débito y el crédito tienen que ocurrir en la misma transacción.

---

## Principio 8: Seguridad por diseño

**Decisión:** Zero Trust, mínimo privilegio y segregación de funciones en todas las capas.

**Justificación:**

1. La naturaleza financiera del sistema exige una protección robusta contra fraude y acceso no autorizado. No hay atajos acá.
2. Las regulaciones (LOPDP, ISO 27001, OWASP) lo exigen como requisito mínimo, así que no es negociable.

---

# Arquitectura General

## Visión general

La solución está pensada en **13 dominios** organizados bajo un modelo de microservicios orientado a dominios (DDD). Como referencia principal usamos **BIAN** (Banking Industry Architecture Network) y a **TM Forum** lo complementamos para el gobierno de APIs.

## Dominios y microservicios

| # | Dominio | Responsabilidad principal | Servicios clave |
|---|---|---|---|
| 1 | Identidad y Acceso | Autenticación, sesiones, dispositivos, MFA | IdP OAuth 2.0/OIDC, Sesiones, Factores |
| 2 | Clientes | Perfil, consolidación, adaptador complementario | Perfil, Adaptador, Consentimientos |
| 3 | Productos y Cuentas | Cuentas, saldos, adaptador Core | Cuentas, Saldos, Adaptador Core |
| 4 | Movimientos y Estados | Consulta movimientos, generación documentos | Movimientos, Estados de Cuenta |
| 5 | Beneficiarios | Alta, validación, límites, enfriamiento | CRUD Beneficiarios, Verificación |
| 6 | Transferencias | Orquestación, máquina de estados, idempotencia | Orquestador, Saga, Outbox, Inbox |
| 7 | Pagos | Pagos de servicios básicos, proveedores | Pagos, Adaptadores proveedores |
| 8 | Onboarding y KYC | Validación documental, facial, AML | Orquestador KYC, Validación, Liveness |
| 9 | Riesgo y Antifraude | Reglas, scoring, device fingerprint | Motor reglas, Scoring, Consola |
| 10 | Notificaciones | Plantillas, correo, push, reintentos | Plantillas, SES adapter, FCM adapter |
| 11 | Auditoría | Ingesta, sanitización, persistencia inmutable | Ingesta, WORM, Consulta |
| 12 | Documentos | Comprobantes, estados de cuenta, S3 | Generador, Almacenamiento |
| 13 | BFF | Adaptación por canal | Web BFF, Mobile BFF |

## Patrones arquitectónicos

Acá te dejo la tabla de patrones que usamos y por qué los elegimos:

| Patrón | Uso | Justificación |
|---|---|---|
| Saga Orquestada | Transferencias | Control centralizado, trazabilidad, compensación |
| Transactional Outbox | Publicación de eventos | Consistencia entre dominio y mensajería |
| Inbox Pattern | Consumo de eventos | Deduplicación, idempotencia |
| Circuit Breaker | Integración Core/externos | Tolerancia a fallos, degradación elegante |
| Bulkhead | Integración interbancaria | Aislamiento de fallos por recurso |
| Repository | Acceso a datos | Abstracción, testabilidad |
| Anti-Corruption Layer | Integración con sistemas legados | Protección del dominio |
| Cache-aside | Caché Redis | Optimización de lecturas frecuentes |
| CQRS selectivo | Consulta de movimientos | Separación lectura/escritura donde aporta valor |
| BFF | Adaptación por canal | Respuestas específicas por frontend |

## Diagrama de Contexto

El diagrama de contexto te muestra el sistema de Banca BP como una caja negra que interactúa con los siguientes actores y sistemas:

**Actores:**
- Cliente BP (persona natural)

**Sistemas externos:**
- Core bancario (datos, movimientos, productos)
- Sistema complementario de cliente
- Proveedor de identidad (OAuth 2.0/OIDC)
- Registro Civil
- Proveedor biométrico
- Red interbancaria
- Proveedores de servicios básicos
- Correo electrónico (SES)
- Push notifications (FCM)
- SIEM

> Ver diagrama completo en `diagrams/01-c4-contexto.drawio`

## Diagrama de Contenedores

En el diagrama de contenedores ves las aplicaciones, bases de datos y todos los componentes del sistema:

**Zona pública:**
- SPA React + CDN/WAF
- App Flutter (iOS/Android)

**Zona DMZ:**
- API Gateway
- ALB
- Route 53

**Zona privada (EKS):**
- Web BFF + Mobile BFF
- 13 dominios de microservicios
- Amazon SQS + EventBridge
- Aurora PostgreSQL
- ElastiCache Redis
- S3 (documentos)

**Sistemas externos:**
- Core, IdP, SES, FCM, Interbancaria, SIEM

> Ver diagrama completo en `diagrams/02-c4-contenedores.drawio`

## Diagrama de Componentes (Transferencias)

El diagrama de componentes se enfoca en el dominio de Transferencias, que es de los más complejos, y te muestra:

**Capas:**
- API/Controller: TransferController con Idempotency-Key
- Aplicación: TransferApplicationService, IdempotencyManager
- Dominio: TransferDomainService, SagaOrchestrator, StateMachine, Transfer Entity
- Infraestructura: CoreAdapter, InterbankAdapter, AntifraudAdapter, OutboxPublisher, InboxConsumer, CacheAdapter, NotificationPublisher, AuditPublisher, DocumentGenerator, CircuitBreaker
- Persistencia: TransferRepository, OutboxRepository, InboxRepository

**Máquina de estados:**
RECEIVED → VALIDATING → AUTHENTICATION_REQUIRED → AUTHORIZED → PROCESSING → PENDING_EXTERNAL → COMPLETED / REJECTED / FAILED / EXPIRED

> Ver diagrama completo en `diagrams/03-c4-componentes.drawio`

## Integración

La capa de integración es clave para conectar todo el ecosistema. Está compuesta por:

- **API Gateway** existente (rate limiting, auth, routing)
- **BFFs** por canal (adaptación de respuestas)
- **Anti-Corruption Layer** (protección contra modelos legados)
- **Adaptadores** con normalización, timeouts, circuit breakers, retries limitados, bulkheads, trazabilidad y mapeo de errores

---

# Diagrama C4 de Contexto

> **Audiencia:** No técnica (gerencia, negocio, stakeholders, QA manual)
> **Archivo:** `diagrams/01-c4-contexto.drawio`
> **Nivel de detalle:** Alto nivel, sin componentes internos

![Diagrama C4 de Contexto — Banca por Internet BP](imagenes/01-c4-contexto.drawio.svg)

---

## ¿Qué es este diagrama y por qué lo tenemos?

Imaginate que alguien te pregunta "¿de qué trata el sistema de Banca por Internet?" y solo tenés un minuto para explicarle. Este diagrama es exactamente eso: una foto de alto nivel que muestra **qué es el sistema, quién lo usa y con qué otros sistemas se conecta**.

Tratamos al sistema como una **caja negra**. No nos importa si usa React o COBOL, si tiene una base de datos o diez. Solo importa: ¿quién lo usa? ¿Con qué se comunica? Es como mirar un mapa de Google desde el satélito: ves las ciudades y las rutas, pero no las calles.

Este nivel de abstracción es perfecto para gerencia y negocio porque no necesitan saber de tecnología. Necesitan entender **qué hace el sistema y qué dependencias tiene**.

---

## Cómo leerlo

El diagrama es bastante intuitivo, pero por si acaso:

1. **El rectángulo azul grande en el centro** es el sistema de Banca por Internet BP. Es el protagonista.

2. **El rectángulo amarillo abajo** es el Cliente BP. Es la única persona que interactúa directamente con el sistema.

3. **Los rectángulos grises alrededor** son los sistemas externos. Son como "vecinos" con los que Banca necesita hablar para funcionar.

Las **líneas continuas** significan que hay una interacción directa (el cliente abre la app). Las **líneas punteadas** significan que Banca se conecta con sistemas de terceros para hacer su trabajo.

---

## ¿Qué puede hacer el cliente con este sistema?

Básicamente, Banca por Internet le permite al cliente hacer desde su casa lo que antes tenía que ir a una sucursal a hacer:

- **Ver sus movimientos** — cuánto tiene, en qué gastó, cuándo le depositaron
- **Transferir dinero** — a sus propias cuentas o a cuentas de otros bancos
- **Pagar servicios** — luz, agua, teléfono, internet
- **Administrar beneficiarios** — agregar o quitar las cuentas a las que le puede enviar plata
- **Recibir alertas** — un email o un push cuando pasa algo con su cuenta

---

## ¿Quién usa el sistema?

El usuario es una **persona natural** (no empresas). Puede entrar de dos formas:

| Canal | Qué es | Ejemplo cotidiano |
|---|---|---|
| **Web** | Abre el navegador en su computador y entra a la banca | Transferir plata desde la oficina |
| **Móvil** | Abre la app en el celular, con Face ID o huella | Pagar la luz mientras espera el colectivo |

Los dos canales hablan con el mismo backend, pero la experiencia es distinta. En el celular todo es más rápido y con menos pasos; en la web podés ver tablas más grandes y hacer cosas más complejas.

---

## ¿Con quién habla el sistema?

Acá es donde se pone interesante. Banca por Internet no vive sola en el universo. Necesita conectarse con un montón de sistemas externos para poder funcionar. Agrupémoslos por tipo:

### Los que manejan la plata

| Sistema | Qué hace | Cuándo lo necesitás |
|---|---|---|
| **Core Bancario** | Es el "cerebro" que tiene todas las cuentas, saldos y movimientos | Siempre. Cada consulta, cada transferencia, todo pasa por acá |
| **Sistema Complementario** | Datos extra del cliente que no están en el Core | Cuando mirás tu perfil o te estás registrando |
| **Red Interbancaria** | La autopista que conecta bancos entre sí | Cuando le mandás plata a alguien de otro banco |

### Los que verifican tu identidad

| Sistema | Qué hace | Cuándo lo necesitás |
|---|---|---|
| **Proveedor de Identidad** | Confirma que sos vos (OAuth 2.0) | Cuando te logueás o autorizás una transferencia grande |
| **Registro Civil** | Valida tu cédula o documento oficial | Cuando te registrás por primera vez |
| **Proveedor Biométrico** | Compara tu cara con la foto del documento | También en el registro — para confirmar que no sos un bot |

### Los que te avisan

| Sistema | Qué hace | Cuándo lo necesitás |
|---|---|---|
| **Correo (SES)** | Manda emails con comprobantes y alertas | Después de cada transferencia, o si hay un intento sospechoso |
| **Push (FCM)** | Manda notificaciones al celular | Alertas en tiempo real — "te depositaron", "alguien intentó entrar" |

### Los demás

| Sistema | Qué hace | Cuándo lo necesitás |
|---|---|---|
| **Servicios Básicos** | Las empresas de luz, agua, etc. | Cuando pagás una factura |
| **SIEM** | Un sistema que vigila la seguridad 24/7 | Todo el tiempo, pero en segundo plano — nunca te molesta |

---

## ¿Cómo se conectan todo?

Si dibujamos un esquema rápido:

```
                         ┌─────────────────┐
                         │  Core Bancario  │
                         └────────┬────────┘
                                  │
┌──────────────┐    ┌─────────────▼─────────────┐    ┌──────────────────┐
│  Registro    │◄───│                             │───►│  Proveedor      │
│  Civil       │    │                             │    │  Identidad       │
└──────────────┘    │                             │    └──────────────────┘
                    │   BANCA POR INTERNET BP     │
┌──────────────┐    │         (sistema)           │    ┌──────────────────┐
│  Proveedor   │◄───│                             │───►│  Red             │
│  Biométrico  │    │                             │    │  Interbancaria   │
└──────────────┘    └─────────────▲─────────────┘    └──────────────────┘
                                  │
┌──────────────┐    ┌─────────────┴─────────────┐    ┌──────────────────┐
│  Correo      │◄───│                             │───►│  Servicios       │
│  (SES)       │    │                             │    │  Básicos         │
└──────────────┘    │         Cliente BP          │    └──────────────────┘
                    └─────────────────────────────┘
┌──────────────┐
│  Push (FCM)  │
└──────────────┘
```

El cliente está abajo, el sistema en el centro, y todo lo demás alrededor. Todo entra y sale del cuadro azul.

---

## Las conversaciones entre sistemas

Cada línea del diagrama es en realidad una **conversación**. Algunas son rápidas (como una llamada), otras son como mandar una carta (no esperás respuesta):

| Conexión | Tipo | Qué pasa |
|---|---|---|
| Cliente → Banca | Síncrona | Abrís la app y te muestra tus cuentas al toque |
| Banca → Core | Síncrona | Banca le pregunta al Core "¿cuánto tiene este tipo?" y el Core responde |
| Banca → Proveedor Identidad | Síncrona | "¿Este usuario es legítimo?" — respuesta sí o no |
| Banca → Interbancaria | Síncrona | "Mandale plata a este banco" — y esperás confirmación |
| Banca → Correo | Asíncrona | Le manda el email y listo, no espera que lo leas |
| Banca → Push | Asíncrona | Manda la notificación y sigue con su vida |
| Banca → SIEM | Asíncrona | Le cuenta qué pasó, pero no le importa si el SIEM está dormido |

La diferencia clave: **síncrono** = esperás respuesta (como una llamada telefónica). **Asíncrono** = mandás el mensaje y seguid adelante (como mandar un WhatsApp a las 3am).

---

## Algo que hay que tener en cuenta

- **El Core es vital.** Si el Core se cae, la banca no funciona. Por eso tiene protección: guarda datos en caché (para no depender 100% del Core) y tiene un "circuit breaker" que básicamente dice "si el Core me está fallando mucho, dejó de molestarlo un rato y uso lo que tengo guardado".

- **Las notificaciones no son urgentes para el sistema.** Si el servicio de emails se cae, la transferencia igual se procesa. Los emails se mandan después, cuando todo vaya bien. Nadie murió porque le llegue el comprobante 5 minutos tarde.

- **El SIEM es como un cámara de seguridad.** Está grabando todo, pero si se apaga, vos igual podés entrar y salir de tu casa. No bloquea nada.

- **Ningún sistema externo es "nuestro".** No controlamos el Core, ni al proveedor biométrico, ni a la red interbancaria. Si alguno falla, el sistema tiene que saber manejarlo sin que el cliente se entere (o al menos, sin que le explote todo).

---

# Diagrama C4 de Contenedores

> **Audiencia:** Técnica (DevOps, SRE, tech leads, QA automatizado, DBAs)
> **Archivo:** `diagrams/02-c4-contenedores.drawio`
> **Nivel de detalle:** Medio — aplicaciones, bases de datos, mensajería, infraestructura

![Diagrama C4 de Contenedores — Banca por Internet BP](imagenes/02-c4-contenedores.drawio.svg)

---

## ¿Qué es este diagrama y para qué sirve?

Si el diagrama anterior era la foto desde el satélite, este es el **plano de la casa**. Acá abrimos la caja negra y vemos qué hay adentro: qué tecnologías usamos, cómo están organizadas las capas de red, y cómo viajan los datos de un lado al otro.

Un "contenedor" en C4 no tiene nada que ver con Docker (aunque puede serlo). Es simplemente cualquier **pieza desplegable** del sistema: una app web, una API, una base de datos, una cola de mensajes, un bucket de S3. Cada pieza tiene su tecnología y su trabajo.

Este diagrama es para los que construyen y mantienen el sistema. Si sos DevOps, SRE, o tech lead, esto es lo que necesitás ver.

---

## Cómo está organizado

El diagrama tiene **tres zonas de confianza**, como las capas de una cebolla. Cada capa es más segura que la anterior:

```
┌─────────────────────────────────────────────────────┐
│                  ZONA PÚBLICA                       │
│        (lo que el usuario ve y toca)                │
│                                                     │
│   ┌─────────────┐  ┌─────────────┐                 │
│   │ SPA React   │  │ App Flutter │                 │
│   └──────┬──────┘  └──────┬──────┘                 │
│          └────────┬───────┘                        │
│              ┌────▼────┐                           │
│              │CloudFront│                           │
│              │+ WAF     │                           │
│              └────┬────┘                           │
├───────────────────┼─────────────────────────────────┤
│                  ZONA DMZ                           │
│        (el filtro entre afuera y adentro)           │
│              ┌────▼────┐                           │
│              │Route 53 │                           │
│              └────┬────┘                           │
│              ┌────▼────┐                           │
│              │  ALB    │                           │
│              └────┬────┘                           │
│              ┌────▼────┐                           │
│              │API GW   │                           │
│              └────┬────┘                           │
├───────────────────┼─────────────────────────────────┤
│              ZONA PRIVADA — AWS EKS                 │
│              (el corazón de todo)                   │
│                                                     │
│  ┌─────────┐  ┌─────────┐                          │
│  │ Web BFF │  │Mobile BFF│                          │
│  └────┬────┘  └────┬────┘                          │
│       └──────┬─────┘                               │
│   ┌──────────▼──────────┐                          │
│   │  13 Microservicios  │                          │
│   └──────────┬──────────┘                          │
│              │                                      │
│   ┌──────┬───▼───┬──────┐                          │
│   │Aurora│ Redis │ SQS  │                          │
│   │  PG  │       │+ EB  │                          │
│   └──────┴───────┴──────┘                          │
└─────────────────────────────────────────────────────┘
```

**La regla de oro:** Todo lo que entra al sistema pasa por las tres capas en orden. Pública → DMZ → Privada. No hay atajos. Si algo llega directo a la zona privada, algo está muy mal.

---

## Zona Pública — Donde está el usuario

Esta es la parte de internet. Es donde vive el cliente y donde empieza todo.

### La app web (React)

| Qué es | Detalle |
|---|---|
| **Tecnología** | React + TypeScript, organizada en microfrontends |
| **Qué hace** | La app que el cliente abre en el navegador |
| **Seguridad** | CSP (qué scripts puede cargar), protección contra XSS y CSRF |
| **Cómo llega** | No se sirve desde el backend. Va por CDN/WAF → ALB → API Gateway |

**¿Por qué microfrontends?** Porque es como tener varias mini-aplicaciones dentro de una. Si el módulo de "Pagos" se rompe, "Transferencias" sigue funcionando. Equipo A puede desplegar sin esperar a equipo B.

### La app móvil (Flutter)

| Qué es | Detalle |
|---|---|
| **Tecnología** | Flutter — un solo código para iOS y Android |
| **Qué hace** | App nativa con acceso a Face ID, huella, cámara |
| **Seguridad** | Las credenciales se guardan en Keychain (iOS) o Keystore (Android). Detecta si el celular está rooteado |
| **Cómo llega** | HTTPS directo a la API Gateway |

**¿Por qué Flutter?** Porque con un solo codebase tenés app para los dos sistemas operativos, con rendimiento nativo. La biometría se conecta directo al hardware del celular.

### CloudFront + WAF

| Qué es | Detalle |
|---|---|
| **Qué hace** | CDN global + firewall. Reparte contenido estático y filtra ataques |
| **Protege contra** | DDoS, inyección SQL, XSS, rate limiting por IP |
| **Caché** | JS, CSS e imágenes se cachean en edge locations — el usuario descarga rápido |

---

## Zona DMZ — El filtro

La DMZ es la **zona intermedia** entre internet y la red privada. Piensa en ella como la recepción de un edificio: te filtra, te autentica, y te dice a qué piso ir.

### Route 53

| Qué es | Detalle |
|---|---|
| **Qué hace** | DNS administrado + failover automático |
| **En la práctica** | Si la región principal se cae, Route 53 redirige todo a la segunda región sin que nadie haga nada |

### ALB (Application Load Balancer)

| Qué es | Detalle |
|---|---|
| **Qué hace** | Distribuye el tráfico, verifica que todo esté sano, termina la conexión HTTPS |
| **Multi-AZ** | Sí — manda tráfico a dos zonas de disponibilidad distintas |
| **Health checks** | Antes de mandar un request a un pod, verifica que esté vivo. Si no, lo salta |

### API Gateway

| Qué es | Detalle |
|---|---|
| **Qué hace** | Rate limiting (cuántos requests por minuto), autenticación (¿quién sos?), routing (¿a dónde vas?) |
| **Seguridad** | Valida JWT, aplica throttling por cliente |
| **Routing** | Si venís de web, te manda al Web BFF. Si venís de la app, al Mobile BFF |

**El flujo completo de entrada:**
```
Vos → HTTPS → CloudFront/WAF → ALB (acá se termina el HTTPS) → API Gateway (te autentica) → BFF
```

---

## Zona Privada — Donde vive la lógica

Esta es la zona interna, dentro de un **cluster EKS** (Kubernetes gestionado por AWS). Acá está todo lo que hace el trabajo pesado.

### Los BFFs (Backend for Frontend)

| BFF | Para quién | Qué hace distinto |
|---|---|---|
| Web BFF | La app en el navegador | Manda más datos, menos frecuente — el usuario tiene pantalla grande y wifi |
| Mobile BFF | La app en el celular | Manda menos datos, más frecuente — la batería y los datos móviles son limitados |

**¿Para qué sirven?** Los BFFs son como traductores. Los microservicios internos expone datos genéricos, y el BFF los adapta para cada canal. Web puede mostrar una tabla de 50 movimientos; móvil muestra los últimos 10. Los microservicios no necesitan saber quién está mirando.

### Los 13 microservicios

Cada microservicio es un **dominio de negocio** (DDD). No es una capa técnica, es una área de responsabilidad:

| Dominio | Qué maneja | Protocolo |
|---|---|---|
| Identidad y Acceso | Login, sesiones, MFA | REST |
| Clientes | Perfil, datos personales | REST |
| Productos y Cuentas | Saldos, cuentas, adaptador al Core | REST |
| Movimientos | Historial, estados de cuenta | REST |
| Beneficiarios | Las cuentas a las que podés mandar plata | REST |
| Transferencias | El más complejo — usa Saga y máquina de estados | REST + Eventos |
| Pagos | Pago de servicios, adaptadores de proveedores | REST + Eventos |
| Onboarding KYC | Registro de nuevos clientes con verificación | REST |
| Antifraude | Evaluación de riesgo en tiempo real | REST |
| Notificaciones | Emails y pushes | Eventos |
| Auditoría | Registro inmutable de todo lo que pasa | Eventos |
| Documentos | Comprobantes PDF, estados de cuenta | Eventos |
| BFF | Los dos traductores de arriba | REST |

**¿Cómo se comunican entre sí?** Principalmente de forma **asíncrona**, usando eventos en EventBridge. Solo hablan por REST cuando necesitan una respuesta inmediata (como validar si una cuenta destino existe antes de transferir).

### Mensajería

| Servicio | Para qué | Garantía |
|---|---|---|
| **SQS** | Colas de salida: auditoría, notificaciones, documentos, antifraude | At-least-once |
| **EventBridge** | Eventos entre dominios, invalidación de caché | At-least-once |

**Cómo funciona en la práctica:**
- Cada cola tiene una **DLQ** (cola de respaldo). Si un mensaje falla 3 veces, va a la DLQ para que alguien lo revise manualmente.
- Los reintentos usan **exponential backoff + jitter** — cada vez esperan un poco más, y se le agrega un factor aleatorio para que todos los servicios no se "lanzan" al mismo tiempo.
- Para auditoría usamos **SQS FIFO** porque el orden importa.

**Ejemplo de flujo asíncrono:**
```
Transferencias publica evento → SQS lo recibe → Auditoría lo registra → Notificaciones manda email/push
```

### Almacenamiento

| Servicio | Para qué | Configuración |
|---|---|---|
| **Aurora PostgreSQL** | Base de datos principal | Multi-AZ (si una zona se cae, la otra toma el control), esquemas separados por dominio |
| **ElastiCache Redis** | Caché + locks distribuidos | Multi-AZ, réplica de lectura |
| **S3** | Documentos (comprobantes, estados de cuenta) | Cifrados, con URLs que expiran, borrado automático después de un tiempo |

**Lo de los esquemas por dominio es clave:** Cada dominio tiene su propia sección en la base de datos. El dominio de Transferencias no puede tocar la tabla de Pagos. Si un dominio crece mucho, se puede separar en su propia instancia de PostgreSQL sin tocar a los demás.

**Redis tiene varios trabajos:**
- Caché de datos que se consultan seguido (saldos, perfil)
- Lock distribuido (para que dos transferencias no debiten la misma plata al mismo tiempo)
- Registro temporal de keys de idempotencia
- Rate limiting distribuido

### Los sistemas externos

| Sistema | Protocolo | Cómo lo protegemos |
|---|---|---|
| Core Bancario | REST | Circuit Breaker + timeout + retry |
| Proveedor Identidad | OAuth 2.0 | Validación de token + refresh de JWKS |
| SES (email) | SMTP/API | Retry + DLQ |
| FCM (push) | HTTP/2 | Retry + DLQ |
| Red Interbancaria | Protocolo específico | Circuit Breaker + timeout extendido + bulkhead |
| SIEM | Eventos async | Cola dedicada — no bloquea nada |

---

## Cómo se conecta todo

| De | A | Protocolo | Tipo | Protección |
|---|---|---|---|---|
| SPA | CDN/WAF | HTTPS | Síncrono | WAF |
| CDN/WAF | ALB | HTTPS | Síncrono | Anti-DDoS |
| ALB | API Gateway | HTTPS | Síncrono | TLS |
| API Gateway | BFFs | REST | Síncrono | JWT + rate limit |
| BFFs | Microservicios | REST | Síncrono | Auth interna |
| Microservicios | PostgreSQL | SQL | Síncrono | Connection pool + retry |
| Microservicios | Redis | Redis | Síncrono | Connection pool + TTL |
| Microservicios | SQS | HTTPS | Asíncrono | DLQ + retry |
| SQS | SES/FCM | API | Asíncrono | DLQ |
| Microservicios | Core | REST | Síncrono | Circuit Breaker |
| Microservicios | Interbancaria | Protocolo propio | Síncrono | Circuit Breaker + bulkhead |

---

## Por qué elegimos lo que elegimos

| Decisión | Elegimos | Alternativa | Por qué |
|---|---|---|---|
| Orquestación | EKS | ECS Fargate | Más control, Kubernetes es estándar, portabilidad |
| Base de datos | Aurora PostgreSQL | RDS vanilla | HA nativo, escala mejor, mejor performance |
| Caché | Redis | Memcached | Tiene más estructuras de datos, persiste, tiene pub/sub |
| CDN | CloudFront | Cloudflare | Se integra nativamente con AWS, WAF incluido |
| DNS | Route 53 | CloudDNS | Failover automático, health checks integrados |
| Mensajería | SQS + EventBridge | Kafka | Más barato de operar, managed, suficiente para 3 TPS |

---

# Diagrama C4 de Componentes

> **Audiencia:** Arquitectos y desarrolladores
> **Archivo:** `diagrams/03-c4-componentes.drawio`
> **Nivel de detalle:** Alto — patrones internos, capas, protocolos, máquina de estados

![Diagrama C4 de Componentes — Banca por Internet BP](imagenes/03-c4-componentes.drawio.svg)

---

## ¿Qué es este diagrama y por qué Transferencias?

Si el diagrama anterior mostraba la casa entera, este es el **plano de una habitación específica**: el dominio de Transferencias. Acá vemos cómo está organizado por dentro, qué patrones usamos, y cómo fluyen los datos capa por capa.

¿Por qué Transferencias y no otro dominio? Porque es el más complejo del sistema. Es donde convergen casi todos los patrones transversales: saga, idempotencia, outbox, circuit breaker, máquina de estados. Si entendés Transferencias, entendés cómo funciona todo el resto.

Este diagrama es para arquitectos y devs. Si estás por construir algo similar o estás debuggeando un issue en producción, esto es lo que necesitás.

---

## Cómo leerlo

El diagrama tiene **5 capas apiladas**, como un sándwich. Cada capa solo habla con la que está justo debajo:

```
┌─────────────────────────────────────────────────┐
│            1. API / CONTROLLER                   │  ← Por dónde entra todo
├─────────────────────────────────────────────────┤
│            2. APLICACIÓN                         │  ← Quién coordina
├─────────────────────────────────────────────────┤
│            3. DOMINIO                            │  ← Las reglas de negocio
├─────────────────────────────────────────────────┤
│            4. INFRAESTRUCTURA                    │  ← Adaptadores al mundo exterior
├─────────────────────────────────────────────────┤
│            5. PERSISTENCIA                       │  ← Dónde se guardan los datos
└─────────────────────────────────────────────────┘
```

**La Dependency Rule:** Las flechas van **siempre hacia abajo**. La API llama a Aplicación, Aplicación a Dominio, Dominio a Infraestructura. Si alguna flecha apunta para arriba, algo está mal diseñado. Esta regla existe para que la lógica de negocio nunca dependa de un framework o una base de datos.

A la derecha hay un panel con la **máquina de estados**, que es el mapa del ciclo de vida de una transferencia.

---

## Capa 1: API / Controller

### TransferController

Es la puerta de entrada. Un request REST llega acá y el controller hace lo mínimo indispensable:

1. Recibe el POST `/transfers` con el body de la transferencia
2. Valida que el JSON cumpla el schema (que no manden basura)
3. Saca el `Idempotency-Key` del header (un UUID que manda el cliente)
4. Valida que el JWT sea válido y que el usuario tenga permisos
5. Pasa todo al `TransferApplicationService`

**Lo que NO hace:** No contiene lógica de negocio. No pregunta si la cuenta existe. No calcula límites. Solo valida la entrada y pasa la pelota.

---

## Capa 2: Aplicación

### TransferApplicationService

Es el **director de orquesta**. No hace el trabajo pesado él mismo, pero coordina quién hace qué:

```
1. ¿Ya procesamos esta key de idempotencia? Si sí, devolvé el resultado anterior
2. Creá la transferencia en estado RECEIVED
3. Pedile al DomainService que valide las reglas de negocio
4. Arrancá el SagaOrchestrator
5. Si todo salió bien → devolvé el ID
6. Si algo falló → registrá el error y devolvé un error claro
```

### IdempotencyManager

Acá es donde nos ponemos paranoicos (con razón). En un sistema financiero, una transferencia duplicada es un **incidente crítico**. Por eso tenemos **5 capas de protección**:

| Capa | Qué hace | Velocidad |
|---|---|---|
| 1. Idempotency Key | El cliente manda un UUID. Si reenvía el request, usa el mismo | ~1ms |
| 2. Lock en Redis | Si la key ya está activa en Redis, rechazamos al toque | ~2ms |
| 3. Registro en PostgreSQL | Si la key ya existe en la tabla, devolvemos el resultado previo | ~5ms |
| 4. Constraint único en DB | Si dos requests llegan al mismo tiempo, la DB rechaza el duplicado | ~5ms |
| 5. Deduplicación en SQS | Si el evento se publica dos veces, el consumidor lo detecta | ~10ms |

**¿Tantas capas?** Sí. Porque cada una protege contra un escenario de fallo distinto: red lenta, app duplicada, DB concurrente, mensaje repetido. En plata, si una falla, las otras la cubren.

---

## Capa 3: Dominio

Esta es la capa más importante. Acá vive la **lógica de negocio pura**, sin depender de ninguna tecnología.

### TransferDomainService

Valida las reglas del juego:
- ¿La cuenta origen tiene plata?
- ¿La cuenta destino existe?
- ¿El monto no excede el límite diario?
- ¿Está habilitado para operar a esta hora?

Lo más importante: este servicio **no sabe que existe PostgreSQL ni Redis**. Es puro negocio. Si mañana cambiamos de base de datos, el dominio no se entera.

### SagaOrchestrator

El **jefe de la operación**. Coordina todos los pasos de una transferencia y sabe qué hacer si algo falla.

**¿Por qué Saga y no coreografía?**

| | Saga (lo que elegimos) | Coreografía |
|---|---|---|
| Control | Centralizado — el orquestador sabe todo | Distribuido — cada servicio se las arregla solo |
| Trazabilidad | Fácil — hay un solo punto que sabe qué pasó | Difícil — hay que rastrear eventos por todos lados |
| Si algo falla | El orquestador ejecuta el rollback | Cada servicio tiene que implementar su propio rollback |
| Complejidad | Un componente complejo | Muchos componentes simples |

Para plata, la Saga gana porque necesitás **trazabilidad completa**. Si algo falla, necesitás saber exactamente dónde se cortó la cadena y ejecutar la compensación.

**Los pasos de la Saga:**
```
1. RECIBIR la transferencia
2. VALIDAR que cumpla las reglas de negocio
3. PEDIR autenticación al cliente (MFA o biometría)
4. DEBITAR la cuenta origen (hablar con el Core)
5. ACREDITAR la cuenta destino (Core o Interbancaria)
6. CONFIRMAR si todo salió, o REVERTIR si algo falló
```

Si el paso 5 falla (el otro banco no responde), el Saga revierte el débito del paso 4 y le avisa al cliente. Nadie pierde plata.

### StateMachine

Es el **mapa de estados** de una transferencia. Cada transición tiene reglas claras y no se puede saltear nada.

### Transfer (Entity)

La entidad de dominio con todos sus datos: ID, cuenta origen, cuenta destino, monto, estado, timestamps, metadata.

---

## Capa 4: Infraestructura / Adaptadores

Acá están los **adaptadores** que conectan el dominio con el mundo real. Cada adaptador implementa una interfaz que define el dominio, pero la implementación es intercambiable.

### CoreAdapter

| Qué es | Detalle |
|---|---|
| **Patrón** | Anti-Corruption Layer (ACL) + Circuit Breaker |
| **Conecta con** | El Core Bancario |
| **Protecciones** | Timeout de 3 segundos, 3 reintentos con backoff, circuit breaker |

**¿Qué es un ACL?** El Core Bancario tiene un modelo de datos viejo (probablemente COBOL). El ACL traduce entre el modelo moderno del dominio y el modelo viejo del Core. Si mañana el Core cambia su API, solo cambiamos el ACL, no todo el dominio.

**¿Cómo funciona el Circuit Breaker?**
```
Cerrado (normal) → muchos fallos → Abierto (bloquea llamadas) → timeout → Medio abierto (prueba una) → OK → Cerrado
                                                            → FAIL → Abierto
```

Básicamente, si el Core nos falla mucho, dejamos de molestarlo un rato y usamos lo que tenemos en caché. Cuando se "enfría", probamos de nuevo.

### InterbankAdapter

| Qué es | Detalle |
|---|---|
| **Patrón** | Circuit Breaker + Bulkhead |
| **Conecta con** | Red Interbancaria |
| **Protecciones** | Timeout de 30 segundos, bulkhead para aislar recursos |

**¿Por qué 30 segundos?** Porque las transferencias interbancarias son más lentas. El Core responde en ~500ms; la red interbancaria puede tardar entre 5 y 15 segundos.

**¿Qué es Bulkhead?** Es como poner una pared entre la sección de interbancaria y el resto del sistema. Si la interbancaria se cae y consume todos los threads, el resto del sistema sigue funcionando normal.

### AntifraudAdapter

Evalúa el riesgo antes de procesar. Mira el device fingerprint, la velocidad de transacciones, y genera un score. Si es bajo riesgo, sigue. Si es medio, pide MFA extra. Si es alto, revisa o rechaza.

### OutboxPublisher

Este es un patrón que resuelve un problema clásico: **¿cómo garantizo que si la transferencia se guarda en la BD, el evento también se publique?**

- Si publico primero y la BD falla → tengo un evento fantasma
- Si guardo primero y la publicación falla → nadie se entera

**La solución:** Guardo el evento en una tabla `outbox` **dentro de la misma transacción** que la transferencia. Un proceso separado (polling o CDC) lee la tabla outbox y publica a SQS. Así los dos siempre quedan consistentes.

### InboxConsumer

Hace lo contrario del Outbox: recibe eventos de otros servicios y se encarga de **deduplicarlos**. Si el mismo mensaje llega dos veces, lo procesa una sola.

### CacheAdapter

Cache-aside con invalidación por eventos. Los TTLs tienen jitter (±10%) para que todos los datos no expiren al mismo tiempo y se genere un "thundering herd".

### NotificationPublisher y AuditPublisher

- **Notificaciones:** Servicio → SQS → Consumidor → SES (email) o FCM (push)
- **Auditoría:** Servicio → Cola dedicada → Ingesta → WORM → SIEM. Append-only, inmutable, con retención regulatoria.

### DocumentGenerator

Genera comprobantes PDF de forma asíncrona. El evento llega, se genera el PDF, se sube a S3 cifrado, y se crea una URL firmada que expira en 15 minutos.

---

## Capa 5: Persistencia

### TransferRepository

Patrón Repository sobre PostgreSQL. Usa restricción unique (para idempotencia) y optimistic locking (para evitar writes perdidos).

### OutboxRepository

Lee la tabla outbox cada 500ms, o usa CDC con Debezium para capturar cambios en tiempo real.

### InboxRepository

Restricción unique en PostgreSQL para deduplicación a nivel de base de datos.

### Dónde se guardan los datos

| Componente | Para qué |
|---|---|
| **Aurora PostgreSQL** | Almacenamiento principal, esquema `transfers` |
| **Redis ElastiCache** | Lock temporal para idempotencia, caché de lecturas |

---

## La máquina de estados

Esta es la **hoja de ruta** de una transferencia. Cada estado tiene reglas claras y no se puede saltar ningún paso:

```
                         ┌──────────────────┐
                         │     EXPIRED      │  ← se acabó el tiempo
                         └────────▲─────────┘
                                  │ (desde cualquier estado activo)
┌──────────┐    ┌─────────────────▼─────────────────┐    ┌──────────────────────┐
│ RECEIVED │───▶│           VALIDATING              │───▶│ AUTHENTICATION_REQ   │
└──────────┘    └─────────────────┬─────────────────┘    └──────────┬───────────┘
                                  │                                  │
                                  │ falla validación                 │ MFA aprobada
                                  ▼                                  ▼
                          ┌──────────────┐              ┌──────────────────────┐
                          │   REJECTED   │◀─────────────│     AUTHORIZED      │
                          └──────────────┘              └──────────┬───────────┘
                                                                   │
                                                                   ▼
                                                        ┌──────────────────────┐
                                                        │     PROCESSING      │
                                                        └──────────┬───────────┘
                                                                   │
                                                      ┌────────────┼────────────┐
                                                      │            │            │
                                                      ▼            ▼            ▼
                                              ┌──────────┐ ┌──────────┐ ┌──────────┐
                                              │ PENDING  │ │  FAILED  │ │ COMPLETED│
                                              │ EXTERNAL │ └──────────┘ └──────────┘
                                              └────┬─────┘
                                                   │
                                                   ▼
                                            ┌──────────────┐
                                            │  COMPLETED   │
                                            └──────────────┘
```

### Cada estado significa esto:

| Estado | Qué significa | Adónde puede ir |
|---|---|---|
| **RECEIVED** | Llegó la transferencia, esperando que la revisen | VALIDATING, EXPIRED |
| **VALIDATING** | Se están chequeando las reglas de negocio | AUTHENTICATION_REQ, REJECTED, EXPIRED |
| **AUTHENTICATION_REQ** | Esperando que el cliente confirme con MFA o biometría | AUTHORIZED, REJECTED, EXPIRED |
| **AUTHORIZED** | Todo bien, lista para procesar | PROCESSING, EXPIRED |
| **PROCESSING** | Se está debitando y acreditando | COMPLETED, FAILED, PENDING_EXTERNAL, EXPIRED |
| **PENDING_EXTERNAL** | Esperando respuesta del otro banco (transferencia interbancaria) | COMPLETED, FAILED, EXPIRED |
| **COMPLETED** | Listo, la plata llegó | Estado final |
| **REJECTED** | No pasó la validación o la autenticación | Estado final |
| **FAILED** | Algo falló durante el procesamiento | Estado final |
| **EXPIRED** | Se acabó el tiempo (timeout global de 30 min) | Estado final |

### Las transiciones que más importan:

- **VALIDATING → REJECTED:** La cuenta no existe, no hay saldo, o el monto es demasiado grande.
- **AUTHENTICATION_REQ → AUTHORIZED:** El cliente confirmó con Face ID o código SMS.
- **PROCESSING → FAILED:** El Core respondió con error, o el otro banco no contestó. El Saga revierte el débito.
- **Cualquier estado → EXPIRED:** Pasaron 30 minutos. Se marca como expirada y se ejecuta compensación si hace falta.

---

## Todos los patrones en un vistazo

| Patrón | Dónde está | Para qué sirve |
|---|---|---|
| **Saga Orchestration** | SagaOrchestrator | Coordinar la transferencia completa con compensación si falla |
| **State Machine** | StateMachine | Gestionar estados de forma determinista — no permitir transiciones inválidas |
| **Transactional Outbox** | OutboxPublisher + OutboxRepository | Mantener consistencia entre la BD y las colas de mensajes |
| **Inbox** | InboxConsumer + InboxRepository | Deduplicar mensajes que llegan más de una vez |
| **Circuit Breaker** | CoreAdapter, InterbankAdapter | No colapsar un servicio que está fallando |
| **Bulkhead** | InterbankAdapter | Aislar recursos para que un fallo no contagie al resto |
| **Repository** | TransferRepository | Abstraer el acceso a datos — si cambiamos la BD, solo cambiamos acá |
| **ACL** | CoreAdapter | Traducir entre el modelo moderno y el modelo viejo del Core |
| **Cache-aside** | CacheAdapter | Guardar datos leídos frecuentemente para no golpear la BD todo el tiempo |
| **Idempotencia Multicapa** | IdempotencyManager | Asegurar que cada transferencia se procese exactamente una vez |
| **Application Service** | TransferApplicationService | Separar la orquestación de la lógica de negocio |
| **Domain Service** | TransferDomainService | Contener la lógica de negocio pura, sin depender de tecnología |
| **API Controller** | TransferController | Validar la entrada y enrutar al servicio correcto |

---

# Flujos

## Flujo principal: Transferencia

### Secuencia de pasos

Acá te muestro el paso a paso de una transferencia, que es el flujo más completo que tenemos:

| # | Paso | Componente | Protocolo | Descripción |
|---|---|---|---|---|
| 1 | Solicitud | Cliente | HTTPS | Envía POST /transfers con Idempotency-Key |
| 2 | Validación gateway | API Gateway | HTTP | Rate limiting, JWT validation |
| 3 | Contexto BFF | BFF | HTTP | Adapta request, agrega contexto de usuario |
| 4 | Validación idempotencia | IdempotencyManager | Interno | Verifica clave, retorna resultado previo si existe |
| 5 | Creación | TransferApplicationService | Interno | Crea transferencia en estado RECEIVED |
| 6 | Validación dominio | TransferDomainService | Interno | Valida cuenta origen, beneficiario, límites |
| 7 | Evaluación antifraude | AntifraudAdapter | HTTP | Scoring de riesgo, device fingerprint |
| 8 | Step-up (si aplica) | svc_sesiones | HTTP | MFA adicional si riesgo medio |
| 9 | Registro transaccional | SagaOrchestrator | Interno | Registra en Core (débito) |
| 10 | Outbox | OutboxPublisher | Interno | Registra evento en tabla outbox |
| 11 | Integración Core/externa | CoreAdapter/InterbankAdapter | HTTP | Ejecuta transferencia en sistema destino |
| 12 | Respuesta | SagaOrchestrator | Interno | Cambia estado a COMPLETED o FAILED |
| 13 | Cambio de estado | StateMachine | Interno | Transición de estado |
| 14 | Invalidación caché | EventBridge | Evento | Invalida caché de movimientos |
| 15 | Comprobante | DocumentGenerator | Evento | Genera comprobante PDF |
| 16 | Auditoría | AuditPublisher | Evento | Publica evento de auditoría |
| 17 | Notificación | NotificationPublisher | Evento | Envía notificación por correo/push |

### Garantías

Estas son las garantías que resguardan la integridad del flujo:

- **Idempotencia:** Misma clave + mismo payload = resultado previo
- **At-least-once:** Outbox + DLQ + reintentos
- **Compensación:** Si falla paso 9-11, Saga ejecuta reversión
- **Trazabilidad:** Correlation ID贯穿 todo el flujo

---

## Flujo: Autenticación

| # | Paso | Componente | Descripción |
|---|---|---|---|
| 1 | Acceso | SPA/App | Usuario ingresa credenciales |
| 2 | Redirect | BFF → IdP | Authorization Code + PKCE |
| 3 | Autenticación | IdP | Valida credenciales |
| 4 | MFA (si aplica) | IdP → svc_sesiones | Step-up根据 riesgo |
| 5 | Token | IdP → BFF | Access token + Refresh token |
| 6 | Sesión | BFF | Cookie HttpOnly (web) / Keychain (móvil) |

**Flujo recomendado:** Authorization Code Flow + PKCE. La verdad es que es la opción más segura para lo que necesitamos:
- Seguro para SPA y móvil
- No expone tokens en URL (a diferencia de Implicit Flow)
- PKCE protege contra ataques de interpelación

---

## Flujo: Onboarding / KYC

| # | Paso | Componente | Descripción |
|---|---|---|---|
| 1 | Consentimiento | App | Usuario acepta términos |
| 2 | Captura documento | App | Foto de cédula/identificación |
| 3 | Validación documental | svc_kyc → Registro Civil | Verifica datos |
| 4 | Selfie | App | Captura de rostro |
| 5 | Liveness activa | svc_facial | Detecta vida real |
| 6 | Comparación facial | svc_facial | Compara selfie vs. documento |
| 7 | Anti-spoofing | svc_facial | Detecta deepfakes |
| 8 | AML | svc_kyc | Listas restrictivas |
| 9 | Creación | svc_kyc | Crea o vincula cliente |
| 10 | Registro dispositivo | svc_sesiones | Registra dispositivo |
| 11 | Credenciales | svc_idp | Configura usuario/contraseña |
| 12 | Activación | svc_idp | Activa cuenta |

---

## Flujo: Notificación

| # | Paso | Componente | Descripción |
|---|---|---|---|
| 1 | Evento | Microservicio | Genera evento (transferencia, pago, etc.) |
| 2 | Publicación | NotificationPublisher | Publica a SQS |
| 3 | Consumo | Consumidor notif | Procesa evento |
| 4 | Plantilla | svc_notif | Selecciona plantilla |
| 5 | Envío | SES / FCM | Envía correo o push |
| 6 | Reintento (si falla) | SQS DLQ | Hasta 3 reintentos |
| 7 | Proveedor alterno | Fallback | Si SES falla, intenta FCM o viceversa |

**Nota:** La transacción no se revierte por fallo de notificación. O sea, si la notificación falla, la transferencia o el pago igual queda registrado.

---

## Flujo: Auditoría

| # | Paso | Componente | Descripción |
|---|---|---|---|
| 1 | Evento | Microservicio | Genera evento de auditoría |
| 2 | Publicación | AuditPublisher | Publica a cola dedicada |
| 3 | Ingesta | svc_audit | Recibe y procesa |
| 4 | Sanitización | svc_audit | Enmascara datos sensibles |
| 5 | Persistencia | svc_audit → DB | Append-only, WORM |
| 6 | Envío SIEM | svc_audit → SIEM | Envía eventos de seguridad |

**Garantías:**
- Append-only (sin update/delete desde la aplicación)
- WORM (Write Once Read Many)
- Correlation ID y Transaction ID
- No bloquea operaciones

---

# Autenticación

## Estándar

Para la autenticación usamos **OAuth 2.0 / OpenID Connect** con el Identity Provider (IdP) que ya tiene la compañía. No reinventamos la rueda, usamos lo que ya está funcionando.

## Flujo recomendado: Authorization Code Flow + PKCE

### ¿Por qué PKCE?

Básicamente, PKCE es la forma segura de manejar la autenticación tanto en SPA como en móvil. Te explico por qué lo elegimos:

1. **Protección contra interpelación (authorization code interception):** PKCE genera un code_verifier que demuestra que quien canjea el código es quien inició el flujo.
2. **Seguro para SPA:** No almacena tokens en localStorage (usa cookies HttpOnly a través del BFF).
3. **Seguro para móvil:** Usa deep links con validación de aplicación.
4. **Recomendado por OAuth 2.0 Security BCP (RFC 9700).**

### ¿Por qué no Implicit Flow?

Te conviene saber por qué descartamos el Implicit Flow:

- Expone tokens en la URL
- No soporta refresh tokens
- Vulnerable a ataques de acceso por scripts maliciosos
- Deprecated en OAuth 2.1

### Flujo paso a paso

Acá te dejo el diagrama del flujo completo para que lo tengas de referencia:

```
┌─────────┐     ┌─────────┐     ┌─────────┐     ┌─────────┐
│  SPA /  │     │   BFF   │     │   IdP   │     │  API    │
│  App    │     │         │     │         │     │Gateway  │
└────┬────┘     └────┬────┘     └────┬────┘     └────┬────┘
     │               │               │               │
     │ 1. GET /auth  │               │               │
     │──────────────▶│               │               │
     │               │               │               │
     │ 2. code_challenge (PKCE)     │               │
     │──────────────────────────────▶│               │
     │               │               │               │
     │ 3. authorization_code        │               │
     │◀──────────────────────────────│               │
     │               │               │               │
     │ 4. code + code_verifier      │               │
     │──────────────▶│               │               │
     │               │               │               │
     │               │ 5. token request                │
     │               │──────────────▶│               │
     │               │               │               │
     │               │ 6. access_token + refresh_token│
     │               │◀──────────────│               │
     │               │               │               │
     │ 7. Cookie HttpOnly / Keychain│               │
     │◀──────────────│               │               │
     │               │               │               │
     │ 8. API request con Bearer    │               │
     │──────────────────────────────────────────────▶│
```

## Tokens

| Token | Duración | Uso | Almacenamiento |
|---|---|---|---|
| Access token | 5-10 minutos | Acceso a APIs | Cookie HttpOnly (web), Keychain/Keystore (móvil) |
| Refresh token | Rotativo, mayor duración | Renovación de access token | Cookie HttpOnly (web), Keychain/Keystore (móvil) |
| OTP/Challenge | 30-90 segundos | Autenticación de pasos sensibles | Memoria volátil |

### Almacenamiento seguro

Acá es donde tenés que ser muy cuidadoso. Te dejo la tabla de lo que sí y lo que no:

| Canal | Método | Nunca usar |
|---|---|---|
| Web | Cookie HttpOnly, Secure, SameSite (a través del BFF) | localStorage, sessionStorage |
| Móvil | iOS Keychain, Android Keystore | SQLite, SharedPreferences, DB local |

## MFA (Multi-Factor Authentication)

### Basado en riesgo

La idea es simple: cuanto más riesgo, más factores exigimos.

| Nivel de riesgo | Acción |
|---|---|
| Bajo | Solo credenciales |
| Medio | Credenciales + OTP o biometría |
| Alto | Credenciales + OTP + biometría |

### Factores disponibles

| Factor | Uso | Ejemplo |
|---|---|---|
| Contraseña | Factor principal | Login inicial |
| Biometría local | Factor secundario (post-onboarding) | Huella, rostro |
| OTP | Step-up para operaciones sensibles | Código de 6 dígitos |
| Push approval | Futuro | Aprobación desde另一aplicación |
| Passkeys | Futuro | FIDO2/WebAuthn |

## Rotación de Refresh Tokens

La rotación de refresh tokens es un tema que no podés ignorar. Te cuento cómo funciona:

- Cada uso de refresh token genera uno nuevo
- Si se detecta reutilización de un refresh token revocado, se revocan todos los tokens del usuario
- Asociación de sesión a dispositivo

## Duración de sesión

| Parámetro | Valor |
|---|---|
| Timeout por inactividad | 15 minutos |
| Duración absoluta | 8 horas |
| Reautenticación | Para operaciones de alto valor |

## Recomendaciones para el IdP

Estas son las configuraciones que te recomiendo implementar en el IdP:

1. Configurar el Authorization Code Flow + PKCE como flujo predeterminado
2. Habilitar refresh token rotation
3. Configurar detección de reutilización
4. Implementar revocación de tokens
5. Asociar sesiones a dispositivos
6. Soportar MFA basado en riesgo

---

# Onboarding y KYC

## Descripción

El sistema de onboarding es el que permite que nuevos usuarios se registren. Para eso, verificamos su identidad a través de documentos, reconocimiento facial y validación contra fuentes externas. Todo está pensado para cumplir con los requisitos AML/KYC y al mismo tiempo proteger la privacidad del usuario.

## Flujo de onboarding

Acá te muestro el flujo completo paso a paso:

| # | Paso | Componente | Descripción |
|---|---|---|---|
| 1 | Consentimiento | App | Usuario acepta términos y condiciones, política de datos |
| 2 | Captura de documento | App | Foto de cédula/identificación oficial |
| 3 | Validación documental | svc_kyc → Registro Civil | OCR + verificación contra Registro Civil |
| 4 | Validación de datos | svc_kyc | Cruce de información documento vs. Registro |
| 5 | Captura de selfie | App | Foto del rostro del usuario |
| 6 | Liveness activa | svc_facial | Detección de vida real (no foto/video) |
| 7 | Comparación facial | svc_facial | Matching selfie vs. documento |
| 8 | Anti-spoofing / deepfake | svc_facial | Detección de fraude biométrico |
| 9 | AML / listas restrictivas | svc_kyc | Verificación contra listas PEP/sanciones |
| 10 | Creación o vinculación | svc_kyc | Crea cliente nuevo o vincula existente |
| 11 | Registro de dispositivo | svc_sesiones | Registra dispositivo biométrico |
| 12 | Configuración de credenciales | svc_idp | Usuario + contraseña + factores |
| 13 | Activación | svc_idp | Activa cuenta para acceso normal |

## Proveedores evaluados

Para el KYC y la parte biométrica, evaluamos dos opciones principales:

### Opción 1: AWS

| Servicio | Función |
|---|---|
| Amazon Rekognition | Reconocimiento facial, liveness, comparación |
| Amazon Textract | OCR de documentos |
| Amazon Comprehend | Análisis de texto (AML) |

**Ventajas:**
1. Integración nativa con otros servicios AWS
2. Escalabilidad gestionada
3. Costo por uso

### Opción 2: Azure

| Servicio | Función |
|---|---|
| Azure Face API | Reconocimiento facial, liveness |
| Azure Computer Vision | OCR de documentos |
| Azure Cognitive Services | Análisis de texto |

**Ventajas:**
1. Modelo de liveness más maduro
2. Certificaciones financieras

### Selección recomendada

La recomendación es ir con **AWS** por la integración con la infraestructura existente y el costo. Eso sí, tenés que validar estos puntos antes de cerrar:

- Precisión del liveness detection
- Residencia de datos (regulación)
- Costo por verificación
- Contratos y SLA

## Consideraciones de privacidad biométrica

En cuanto a la privacidad de los datos biométricos, acá no hay espacio para improvisar. Te dejo los principios que seguimos:

| Principio | Implementación |
|---|---|
| No conservar imágenes | Eliminar después de procesar |
| No conservar plantillas | Solo mantener resultado (match/no-match) |
| Evidencia mínima | Mantener hash del resultado, timestamp, score |
| Consentimiento explícito | Términos claros antes de captura |
| Retención mínima | Política de eliminación automática |
| Revisión manual excepcional | Solo bajo sospecha de fraude |
| RBAC y auditoría | Acceso restringido, toda acción registrada |

## Post-onboarding

Una vez que el usuario completó el onboarding, puede acceder al sistema de dos formas:

| Método | Descripción |
|---|---|
| Usuario y contraseña | Credenciales configuradas en paso 12 |
| Biometría local | Huella o rostro (desbloquea material protegido en Keychain/Keystore) |

**Nota:** La biometría desbloquea material protegido localmente. Para operaciones de riesgo, el servidor solicita step-up adicional. O sea, la biometría es cómoda para el día a día, pero si querés hacer algo delicado, te vamos a pedir más.

## Controles de seguridad

| Control | Descripción |
|---|---|
| Device binding | Dispositivo registrado asociado al usuario |
| Root/jailbreak detection | Bloquea dispositivos comprometidos |
| Pinning con rotación | Certificate pinning para APIs |
| Attestation | Verifica integridad del dispositivo |
| Bloqueo por versión | Versión mínima de la app |
| Caché local cifrada | Datos mínimos, cifrados |

---

# Caché

## Servicio

**Amazon ElastiCache Redis** (Multi-AZ con réplica)

## Principio fundamental

Acá va una regla de oro que no podés perder de vista: Redis es una **optimización** y **no** una fuente de verdad. O sea, nunca —jamás— almacenás en Redis datos que no estén primero en el Core o en PostgreSQL. Si Redis se cae, el sistema sigue funcionando. Esa es la idea.

## Usos principales

| Uso | Descripción |
|---|---|
| Caché distribuida | Reducir latencia en consultas frecuentes |
| Idempotencia temporal | Lock de corta duración para prevención de duplicados |
| Rate limiting | Control de tasa de solicitudes por usuario |
| Locks de corta duración | Coordinación transitoria entre instancias |
| Coordinación transitoria | Bloqueo de recursos compartidos |
| Protección contra cache stampede | Refresh-ahead y single-flight |

## Política de caché por tipo de dato

| Dato | Estrategia | TTL | Justificación |
|---|---|---|---|
| Catálogos (proveedores, tipos) | Cache-aside + refresh-ahead | 30-60 min | Cambian raramente |
| Datos básicos poco variables | Cache-aside | 5-15 min | Nombre, email, teléfono |
| Productos bancarios | Cache-aside | 2-5 min | Cuentas, saldos referencial |
| Movimientos recientes | Cache-aside + invalidación | Hasta 5 min | Últimos 10-20 movimientos |
| Saldos | **Sin caché funcional** | Tiempo real | Siempre consulta Core |
| Idempotencia | Registro temporal | 1-24 horas | Prevención de duplicados |
| Lock | Coordinación breve | Segundos | No horas |

## Estrategias de caché

### Cache-aside (Lazy Loading)

```
Servicio → ¿Está en Redis? → Sí → Retorna valor
                    ↓
                    No → Consulta Core/DB → Guarda en Redis → Retorna valor
```

**Ventajas:**
1. Solo cacheás lo que realmente se solicita — no desperdicias memoria con datos que nadie pidió
2. Si Redis se cae, no pasa nada: el servicio sigue andando con fallback al Core
3. El TTL se maneja solo, así que no tenés que preocuparte por la expiración

### Invalidación por eventos

```
Transferencia completada → EventBridge → Invalidar caché de movimientos
```

**Justificación:**
1. Así mantenemos la consistencia eventual — cuando se completa una transferencia, invalidamos la caché de movimientos
2. Evitamos que aparezcan datos desactualizados en operaciones financieras, que es algo que no queremos ni en pedo

### Refresh-ahead

```
Catálogos → Se refrescan antes de expirar → Nunca miss en consulta
```

### Jitter en TTL

```
TTL base: 300s → TTL real: 300s ± 30s (aleatorio)
```

**Justificación:** Esto es clave para evitar el cache stampede — si todos los servicios refrescan al mismo tiempo, se te cae Redis. Con el jitter, cada uno lo hace en un momento distinto.

### Single-flight

```
Múltiples solicitudes del mismo dato → Solo una consulta al Core → Resultado compartido
```

### Fallback al Core

```
Redis falla → Circuito se abre → Consulta directa al Core → Degradación elegante
```

## Seguridad en caché

| Regla | Implementación |
|---|---|
| Nunca tokens | No almacenar access/refresh tokens |
| Nunca contraseñas | No almacenar credenciales |
| Nunca OTP | No almacenar códigos de verificación |
| Nunca biometría | No almacenar datos biométricos |
| Cifrado en tránsito | TLS entre servicios y Redis |
| Cifrado en reposo | ElastiCache encryption at rest |
| Autenticación | Auth tokens del clúster |
| Minimización | Solo datos necesarios, sin PII excesivo |

## Disponibilidad

**Opción principal:** ElastiCache Redis/Valkey Multi-AZ con réplica y failover.

**Topología inicial:** Empezamos con primaria-réplica para mantener el costo bajo al principio.
**Evolución:** A medida que el volumen crezca, escalamos a clúster Multi-AZ.

**Si Redis se llega a caer:**
1. Se abre el circuit breaker automáticamente
2. Se consulta directo al Core
3. Sí, la latencia aumenta, pero el servicio sigue disponible — no se cae nada
4. Se dispara una alerta automática para que el equipo se entere

---

# Transferencias

## Descripción

El dominio de transferencias es, sin duda, el más crítico de todo el sistema. Acá es donde se manejan las transferencias entre cuentas propias, del mismo banco e interbancarias, y necesitamos garantías de idempotencia, consistencia y trazabilidad en cada paso.

## Patrón: Saga Orquestada

### ¿Por qué Saga orquestada?

1. **Centraliza estado y trazabilidad:** Tenés un orquestador único que mantiene el estado de cada transferencia. Así sabés exactamente en qué paso está cada una.
2. **Facilita timeouts, reintentos y fallos parciales:** El orquestador se encarga de gestionar las compensaciones automáticamente, sin que tengas que andar implementando eso en cada servicio.
3. **Más controlable que coreografía:** Cuando estás tratando con operaciones financieras, necesitás visibilidad completa del flujo. Con coreografía eso se complica.

### Alternativa evaluada: Coreografía

- Sí, es más desacoplada, pero mucho menos trazable
- Diagnosticar un fallo se vuelve un dolor de cabeza
- Por eso no la recomendamos para transacciones financieras críticas

## Flujo de transferencia

### Pasos detallados

| # | Paso | Estado | Componente | Descripción |
|---|---|---|---|---|
| 1 | Solicitud | - | Controller | POST /transfers con Idempotency-Key |
| 2 | Validación gateway | - | API GW | Rate limiting, JWT validation |
| 3 | Contexto BFF | - | BFF | Adapta request, agrega usuario |
| 4 | Idempotencia | RECEIVED | IdempotencyManager | Verifica clave única |
| 5 | Creación | RECEIVED | AppService | Registra transferencia |
| 6 | Validación dominio | VALIDATING | DomainService | Cuenta origen, beneficiario, límites |
| 7 | Antifraude | VALIDATING | AntifraudAdapter | Scoring de riesgo |
| 8 | Step-up (si aplica) | AUTH_REQUIRED | svc_sesiones | MFA adicional |
| 9 | Autorización | AUTHORIZED | Saga | OK para procesar |
| 10 | Débito Core | PROCESSING | CoreAdapter | Registra débito en Core |
| 11 | Crédito (propias/mismo banco) | PROCESSING | CoreAdapter | Registra crédito |
| 11b | Crédito (interbancaria) | PENDING_EXTERNAL | InterbankAdapter | Envía a red interbancaria |
| 12 | Outbox | - | OutboxPublisher | Registra eventos |
| 13 | Confirmación | COMPLETED | StateMachine | Cambio de estado final |
| 14 | Invalidación | - | EventBridge | Invalida caché movimientos |
| 15 | Comprobante | - | DocumentGenerator | Genera PDF |
| 16 | Auditoría | - | AuditPublisher | Evento de auditoría |
| 17 | Notificación | - | NotifPublisher | Correo + push |

## Máquina de estados

### Estados

| Estado | Descripción | Transiciones posibles |
|---|---|---|
| RECEIVED | Solicitud recibida | → VALIDATING, → EXPIRED |
| VALIDATING | En validación | → AUTH_REQUIRED, → REJECTED |
| AUTHENTICATION_REQUIRED | Espera MFA | → AUTHORIZED, → REJECTED |
| AUTHORIZED | Autorizada | → PROCESSING |
| PROCESSING | En procesamiento | → PENDING_EXTERNAL, → COMPLETED, → FAILED |
| PENDING_EXTERNAL | Espera respuesta externa | → COMPLETED, → FAILED |
| COMPLETED | Exitosa | Terminal |
| REJECTED | Rechazada | Terminal |
| FAILED | Falló | Terminal |
| EXPIRED | Expirada | Terminal |

### Reglas de transición

- Solo podés transicionar desde estados válidos — no hay atajos
- Cada transición genera un evento de auditoría, para tener todo registrado
- Los estados terminales no permiten reversión automática

## Idempotencia multicapa

### Capas de protección

| Capa | Mecanismo | Descripción |
|---|---|---|
| 1 | Idempotency Key | Cliente envía UUID/ULID seguro |
| 2 | Gateway validation | API GW valida header |
| 3 | Service validation | Servicio verifica en Redis |
| 4 | DB constraint | Restricción única en PostgreSQL |
| 5 | Inbox Pattern | Deduplicación de eventos |
| 6 | Core reference | Referencia única en Core |
| 7 | State machine | Estado actual determina acción |
| 8 | Lock Redis | Bloqueo de corta duración |

### Reglas

| Escenario | Resultado |
|---|---|
| Misma clave + mismo payload | Retorna resultado previo |
| Misma clave + payload distinto | Rechaza (422) |
| Clave nueva | Procesa normalmente |

### Duración

- **Idempotencia:** Mínimo 1 hora; se evaluará 24 horas
- **Lock:** Segundos, no horas
- **Timeout obligatorio:** Para locks y operaciones

## Outbox Pattern

### ¿Por qué?

1. Garantiza consistencia entre el estado de la transferencia y la publicación de eventos — los dos van siempre juntos
2. Si el mensajero falla, no se pierde ningún evento
3. Podés reintentar de forma segura sin miedo a duplicados

### Implementación

```
Transferencia completada → INSERT en tabla outbox → Polling/CDC → SQS/EventBridge → Consumidores
```

### Consumidores

| Cola | Consumidor | Acción |
|---|---|---|
| Auditoría | svc_audit | Registro append-only |
| Notificaciones | notif_publisher | Envío SES/FCM |
| Documentos | doc_generator | Generación PDF |
| Caché | cache_adapter | Invalidación Redis |
| Antifraude | svc_antifraude | Análisis post-operación |

## Compensación

Si algún paso de la Saga se llega a fallar:

1. Se ejecutan los pasos de compensación en orden inverso — se desanda todo lo que se hizo
2. Si se debitó pero no se pudo acreditar, se hace la reversión automáticamente
3. Si hasta la reversión falla, queda en estado PENDING_REVIEW para que alguien lo resuelva manualmente
4. Toda compensación genera un evento de auditoría, porque la trazabilidad es innegociable

## Conciliación

- Hacemos una comparación periódica entre los estados locales y el Core para que todo cuadre
- Si detectamos alguna discrepancia, se levanta una alerta automática
- Para los casos excepcionales que requieran intervención humana, hay un proceso de conciliación manual

---

# Mensajería

## Servicio seleccionado

**Amazon SQS + SNS/EventBridge** sobre Kafka.

### ¿Por qué SQS/SNS?

1. **Menor costo y operación para 3 TPS:** SQS es un servicio gestionado que cobra por mensaje — no tenés clusters que mantener ni operar. Para nuestro volumen, esto es lo más razonable.
2. **DLQ, reintentos, cifrado y escalabilidad administrados:** La Dead Letter Queue viene nativa, el cifrado KMS está incluido, y la escalabilidad es automática. Basicamente, AWS se encarga del quilombo operativo.
3. **SQS FIFO permite ordenamiento por grupo y deduplicación auxiliar:** Esto nos sirve para las transferencias donde el orden de procesamiento importa.

### Alternativa evaluada: Kafka

- Sí, es mejor para streaming y replay de alto volumen
- Pero requiere gestión de clusters (ya sea MSK o self-managed), lo cual suma complejidad
- El costo es significativamente mayor para nuestro caso de 3 TPS
- **Lo dejamos reservado para:** streaming y replay de alto volumen que necesitemos a futuro

## Flujos asíncronos

| Flujo | Cola/Topic | Consumidor | Descripción |
|---|---|---|---|
| Auditoría | Cola dedicada | svc_audit | Registro append-only, WORM |
| Notificaciones | Cola notif | notif_publisher | Envío SES/FCM |
| Documentos | Cola docs | doc_generator | Generación PDF, S3 |
| Invalidación caché | EventBridge | cache_adapter | Invalidación Redis |
| Antifraude | Cola antifraude | svc_antifraude | Análisis post-operación |
| Conciliación | EventBridge | svc_conciliacion | Comparación estados |

## Garantía: At-least-once

### Mecanismos de protección

| Mecanismo | Descripción |
|---|---|
| Idempotencia | Consumidores procesan el mismo mensaje múltiples veces sin efecto adverso |
| Outbox Pattern | Eventos publicados desde transacción de base de datos |
| Inbox Pattern | Deduplicación de eventos recibidos |
| Restricciones únicas | DB constraints para prevención de duplicados |
| Consumidores idempotentes | Lógica de negocio tolerante a repetición |
| DLQ | Mensajes que fallan después de reintentos |
| 3 reintentos | Con exponential backoff + jitter |

### Configuración de reintentos

| Parámetro | Valor |
|---|---|
| Máximo de reintentos | 3 |
| Backoff | Exponencial (1s, 2s, 4s) |
| Jitter | ±50% del backoff |
| DLQ después de | 3 reintentos fallidos |
| Visibilidad timeout | 30 segundos |

## Dead Letter Queue (DLQ)

### ¿Qué es?

Es la cola donde caen todos los mensajes que no pudieron ser procesados después de agotar los reintentos máximos. Básicamente, es tu red de seguridad — ahí revisás qué salió mal y lo arreglás.

### Monitoreo

| Métrica | Umbral de alerta |
|---|---|
| Mensajes en DLQ | > 0 |
| Edad del mensaje más antiguo | > 5 minutos |
| Tasa de mensajes a DLQ | > 1% del total |

### Acción

1. Se dispara una alerta automática al equipo de operaciones
2. Se revisan manualmente los mensajes fallidos
3. Se corrige el consumidor o se re-procesa el mensaje
4. Se investiga la causa raíz para que no vuelva a pasar

## SQS FIFO

### Cuándo usar

- En transferencias donde el orden de procesamiento importa — no querés que se procese la crédito antes que la débito
- Cuando necesitás deduplicación basada en contenido

### Configuración

- **Message Group ID:** ID de la transferencia
- **Message Deduplication ID:** Hash del contenido

## EventBridge

### Cuándo usar

- Para eventos entre dominios, no para comunicación punto a punto
- Cuando necesitás reglas de enrutamiento basadas en contenido
- Para integración con múltiples consumidores al mismo tiempo

### Ejemplo

```
Evento: TransferenciaCompletada
Regla: Si destino = "notificaciones" → SQS notificaciones
Regla: Si destino = "auditoria" → SQS auditoría
Regla: Si destino = "cache" → Invalidar Redis
```

---

# Persistencia

## Base de datos principal

**Amazon Aurora PostgreSQL** (Multi-AZ)

### ¿Por qué Aurora PostgreSQL?

1. **Rendimiento:** Es compatible con PostgreSQL pero con mejoras serias de rendimiento — hasta 5x más rápido que PostgreSQL estándar. Para un banco, eso importa.
2. **HA nativa:** Viene con Multi-AZ, failover automático y réplicas de lectura. No tenés que armar nada de eso manualmente.
3. **Escalabilidad:** El storage es elástico y podés escalar la lectura horizontalmente sin dramas.

### Alternativa evaluada: RDS PostgreSQL estándar

- Menor rendimiento para nuestro caso de uso
- Menos opciones de réplica
- El costo es prácticamente igual, así que no hay razón para quedarnos con esto

## Separación lógica

### Modelo: Un clúster, esquemas por dominio

| Dominio | Esquema | Propietario |
|---|---|---|
| Identidad | `auth` | svc_idp |
| Clientes | `customers` | svc_perfil |
| Productos | `products` | svc_cuentas |
| Movimientos | `movements` | svc_movimientos |
| Beneficiarios | `beneficiaries` | svc_benef |
| Transferencias | `transfers` | svc_orquestador |
| Pagos | `payments` | svc_pagos |
| Onboarding | `kyc` | svc_kyc |
| Antifraude | `antifraud` | svc_antifraude |
| Notificaciones | `notifications` | svc_notif |
| Auditoría | `audit` | svc_audit |
| Documentos | `documents` | svc_docs |

### Reglas de ownership

1. Cada servicio solo lee las tablas de su propio esquema — no hay cuchareadas entre esquemas
2. La integración entre dominios se hace por API o eventos, nunca consultando tablas ajenas
3. A futuro, los dominios críticos como Transferencias se separan físicamente
4. Las credenciales son por esquema, no compartidas

## Fuente de verdad

| Datos | Fuente | Descripción |
|---|---|---|
| Saldos, productos, transacciones | Core bancario | Ledger principal |
| Estados de proceso | PostgreSQL nuevo | Estados de Saga, idempotencia |
| Beneficiarios | PostgreSQL nuevo | Alta, validación, límites |
| Consentimientos | PostgreSQL nuevo | Términos aceptados |
| Dispositivos | PostgreSQL nuevo | Registro de dispositivos |
| Preferencias | PostgreSQL nuevo | Configuración de usuario |
| Movimientos | Core + proyección | No es ledger alternativo |

## Patrones de persistencia

| Patrón | Uso | Descripción |
|---|---|---|
| Repository | Acceso a datos | Abstracción del mecanismo de persistencia |
| Unit of Work | Transacciones locales | Agrupa operaciones en una unidad atómica |
| Outbox | Publicación de eventos | Consistencia entre datos y eventos |
| Inbox | Consumo de eventos | Deduplicación |
| Optimistic Locking | Concurrencia | Versionado de filas para evitar sobreescritura |
| CQRS selectivo | Consulta de movimientos | Separación lectura/escritura donde aporta valor |
| Read models | Consultas optimizadas | Proyecciones pre-calculadas |
| Particionamiento | Movimientos por fecha | Particionamiento mensual/anual |

## Réplicas de lectura

| Uso permitido | Uso prohibido |
|---|---|
| Consulta de movimientos | Decisión transaccional fuerte |
| Estados de cuenta | Cálculo de saldos |
| Reportes | Autorización de transferencias |
| Auditoría de solo lectura | Operaciones de escritura |

## Migraciones

- Todas las migraciones se versionan con Flyway — asi mantenemos el historial ordenado
- Las migraciones tienen que ser backward-compatible para que no se rompa nada
- Apuntamos a zero-downtime deployment en cada cambio
- Cada migración tiene un rollback definido, por las dudas

---

# Auditoría

## Alcance

Auditanmos **todas** las acciones del cliente y del sistema — no se escapa nada:

| Categoría | Eventos |
|---|---|
| Autenticación | Login, logout, intento fallido, cambio contraseña |
| Consultas | Saldos, movimientos, productos, perfil |
| Onboarding | Registro, validación facial, activación |
| Beneficiarios | Alta, baja, modificación |
| Transferencias | Creación, procesamiento, completado, rechazo, fallo |
| Pagos | Creación, procesamiento, confirmación |
| Perfil | Cambio de datos personales, preferencias |
| Seguridad | MFA, device binding, sospechoso |
| Antifraude | Evaluación, score, decisión |
| Administrativas | Configuraciones, usuarios internos |
| Integraciones | Llamadas a Core, interbancario, externos |

## Diseño

### Principios

1. **Asíncrona:** La auditoría nunca bloquea una operación — si el sistema de auditoría se cae, la transferencia igual se procesa
2. **Cola dedicada:** Está separada de otras colas de mensajería para que un problema no arrastre a la otra
3. **Append-only:** Solo INSERT, nunca UPDATE/DELETE — una vez que se registra, no se toca más
4. **WORM:** Write Once Read Many — los registros son inmutables
5. **Sin permisos UPDATE/DELETE:** La aplicación no tiene permisos para modificar registros de auditoría
6. **Enmascaramiento:** Los datos sensibles se enmascaran (RUT, cuentas parciales, etc.)
7. **SIEM:** Integración con sistema de monitoreo de seguridad
8. **Correlation ID y Transaction ID:** Trazabilidad completa de principio a fin

### Flujo

```
Evento de negocio → AuditPublisher → Cola dedicada → svc_audit → Sanitización → Persistencia (WORM) → SIEM
```

### Componentes

| Componente | Responsabilidad |
|---|---|
| AuditPublisher | Genera evento de auditoría desde cada microservicio |
| Cola dedicada | SQS queue separada para auditoría |
| svc_audit | Ingesta, sanitización, persistencia |
| Tabla append-only | PostgreSQL con restricción de solo INSERT |
| Integración SIEM | Envío de eventos a CloudWatch/Grafana |

## Estructura de evento de auditoría

```json
{
  "correlationId": "uuid-v4",
  "transactionId": "uuid-v4",
  "timestamp": "2026-07-20T10:30:00Z",
  "userId": "hashed-user-id",
  "action": "TRANSFER_COMPLETED",
  "resource": "transfer/12345",
  "details": {
    "amount": "***",
    "destination": "***4567",
    "type": "INTERBANK"
  },
  "ip": "masked-ip",
  "device": "device-fingerprint",
  "result": "SUCCESS",
  "service": "transfer-service",
  "version": "1.0"
}
```

## Enmascaramiento

| Dato | Método |
|---|---|
| Número de cuenta | Mostrar solo últimos 4 dígitos |
| RUT/cédula | Hash irreversible |
| Montos | Enmascarar en logs, mostrar en consulta autorizada |
| IP | Último octeto enmascarado |
| Correo | Mostrar dominio, enmascarar usuario |

## Garantía de entrega

### Si el sistema de auditoría falla

1. **No bloquea** la operación que ya fue aceptada — la transferencia se procesa igual
2. Usamos **Outbox** para garantizar que el evento se registre eventualmente
3. Tenemos **cola** con **DLQ** para reintentos automáticos
4. Se lanzan **alertas** automáticas cuando hay degradación
5. Hacemos **reconciliación** periódica entre operaciones y auditoría para asegurar que todo cuadre

### Métricas de auditoría

| Métrica | Umbral |
|---|---|
| Eventos procesados vs. generados | Diferencia < 0.1% |
| Latencia de procesamiento | < 5 segundos |
| Tamaño de cola | < 100 mensajes |
| DLQ de auditoría | = 0 mensajes |

## Retención

| Tipo de registro | Retención propuesta | Justificación |
|---|---|---|
| Autenticación | 5 años | Requisito regulatorio financiero |
| Transferencias | 10 años | Obligación bancaria |
| Consultas | 2 años | Operacional |
| Auditoría administrativa | 5 años | Cumplimiento |
| Configuraciones | Vigencia + 2 años | Trazabilidad |

> **Nota:** No fijamos tiempos sin antes validar con el equipo legal. Los valores que ves ahí son propuestas alineadas con la normativa bancaria general, pero hay que confirmarlos.

## Acceso

| Rol | Acceso |
|---|---|
| Auditor | Solo lectura, consulta por filtros |
| Analista antifraude | Lectura de eventos de seguridad |
| Administrador | Configuración de políticas |
| Cliente | **Sin acceso** a tabla de auditoría |
| Desarrollador | **Sin acceso** a datos de producción |

---

# Antifraude

## Descripción

El sistema de antifraude es el que se encarga de evaluar cada operación financiera en tiempo real, revisando que todo esté en orden y detectando cualquier transacción que pueda ser sospechosa. Básicamente, es el guardián que no se duerme.

## Componentes

| Componente | Responsabilidad |
|---|---|
| Motor de reglas | Evalúa reglas predefinidas |
| Scoring | Calcula score de riesgo (0-100) |
| Device fingerprint | Identifica el dispositivo del usuario |
| Velocity checks | Control de frecuencia de operaciones |
| Ubicación aproximada | Geo-IP para detección de anomalías |
| Reputación IP | Base de datos de IPs maliciosas |
| Límites | Diarios y por operación |
| Periodo de enfriamiento | Para beneficiarios nuevos |

## Reglas de evaluación

### Reglas estáticas

| Regla | Acción |
|---|---|
| Monto > umbral diario | Step-up o rechazo |
| Más de N transferencias en M minutos | Bloqueo temporal |
| Beneficiario nuevo + monto alto | Step-up obligatorio |
| Dispositivo no registrado | Step-up obligatorio |
| IP de país diferente al registrado | Step-up |
| Horario fuera de patrón | Score adicional |

### Scoring

| Rango | Nivel de riesgo | Acción |
|---|---|---|
| 0-30 | Bajo | Continuar normalmente |
| 31-60 | Medio | Step-up (MFA adicional) |
| 61-80 | Alto | Revisión manual o rechazo |
| 81-100 | Crítico | Bloqueo inmediato + alerta |

### Device fingerprint

| Señal | Descripción |
|---|---|
| User-Agent | Navegador/app version |
| Idioma | Configuración del dispositivo |
| Zona horaria | Ubicación aproximada |
| Resolución | Pantalla del dispositivo |
| Plataforma | iOS, Android, Windows, etc. |
| Token del dispositivo | Identificador único |

### Velocity checks

| Métrica | Límite | Acción |
|---|---|---|
| Transferencias por hora | 5 | Step-up |
| Transferencias por día | 15 | Alerta |
| Monto por día | $5,000 | Revisión |
| Intentos de login fallidos | 3 | Bloqueo temporal |
| Dispositivos nuevos por mes | 2 | Alerta |

## Decisiones

| Decisión | Descripción | Registro |
|---|---|---|
| Continuar | Riesgo bajo, procede normal | Evento de auditoría |
| Step-up | Solicita MFA adicional | Evento + prompt al usuario |
| Revisión | Enviado a cola de revisión | Evento + notificación a analista |
| Rechazar | Transacción rechazada | Evento + notificación al usuario |
| Bloquear | Cuenta bloqueada temporalmente | Evento + alerta a soporte |

## Cola de revisión

| Campo | Descripción |
|---|---|
| Transaction ID | ID de la transferencia |
| Score | Nivel de riesgo calculado |
| Reglas activadas | Lista de reglas que aplicaron |
| Evidencia | Device fingerprint, IP, ubicación |
| Timestamp | Fecha y hora del evento |
| Estado | Pendiente / Revisado / Escalado |

## Consola autorizada

| Rol | Acciones |
|---|---|
| Analista antifraude | Revisar, aprobar, rechazar, escalar |
| Soporte | Solo lectura, escalar |
| Administrador | Configurar reglas, umbrales |

## Integración con transferencias

```
Transferencia → AntifraudAdapter → Evaluación → Decisión → Saga procede o bloquea
```

**Nota:** La evaluación antifraude es **síncrona** dentro del flujo de transferencia. Si falla, se aplica política de fallback (rechazo por defecto para protección). Es decir, ante la duda, siempre se protege al usuario antes que facilitar la operación.

---

# Alta Disponibilidad y Recuperación ante Desastres

## Objetivos

Acá definimos los números que guían todo el diseño de disponibilidad y recuperación. Son los objetivos que le damos al sistema para saber qué tan resiliente tiene que ser.

| Métrica | Objetivo | Justificación |
|---|---|---|
| SLA | 99.95% | Estándar bancario para servicios digitales |
| RTO | 1 hora | Tiempo máximo de inactividad aceptable |
| RPO | 5 minutos o menor | Pérdida máxima de datos propios |
| RPO Core | Cercano a cero | Operaciones registradas en Core no se pierden |

> Los objetivos se presentan como propuesta, pues el enunciado no fija valores.

## Alta Disponibilidad (HA)

### Multi-AZ

| Componente | Configuración Multi-AZ |
|---|---|
| EKS | Nodos en mínimo 2 AZ |
| Aurora PostgreSQL | Réplica sincrónica automática |
| ElastiCache Redis | Réplica con failover automático |
| ALB | Distribución entre AZ |
| SQS | Servicio gestionado, multi-AZ nativo |

### Redundancia de servicios críticos

| Servicio | Réplicas mínimas | Auto-scaling |
|---|---|---|
| API Gateway | Gestionado, multi-AZ | Automático |
| BFFs | 2 por canal | HPA (Horizontal Pod Autoscaler) |
| Microservicios críticos | 2+ por servicio | HPA |
| Base de datos | 1 primaria + 1 réplica | Storage elástico |
| Redis | 1 primaria + 1 réplica | Manual |

### Patrones de resiliencia

| Patrón | Implementación | Descripción |
|---|---|---|
| Circuit Breaker | Resilience4j / Hystrix | Bloquea llamadas cuando el servicio destino falla |
| Bulkhead | Semáforos por recurso | Aísla fallos por componente |
| Timeouts | Configurados por adaptador | Evita conexiones colgadas |
| Graceful degradation | Respuestas parciales | Funcionalidad reducida pero disponible |
| Retry with backoff | Exponencial + jitter | Reintentos inteligentes |
| Anti-affinity | PodAntiAffinity en K8s | Pods críticos en diferentes nodos |
| PDB | PodDisruptionBudget | Mínimo de pods disponibles durante mantenimiento |

### Degradación ante fallo del Core

| Componente | Comportamiento |
|---|---|
| Saldos | Nunca cacheado como actual; mensaje de "no disponible" |
| Datos básicos | Caché con marca de antigüedad |
| Movimientos | Caché con marca de antigüedad |
| Transferencias | Bloqueadas o pendientes solo con garantías |
| Pagos | Bloqueados con mensaje claro |

**Regla:** Sin reintentos agresivos contra el Core. Circuit breaker con umbral bajo.

## Recuperación ante Desastres (DR)

### Estrategia: Warm Standby / Pilot Light

| Elemento | Región primaria (sa-east-1) | Región DR |
|---|---|---|
| EKS | Activo | Configurado, escala reducida |
| Aurora | Primaria | Réplica cross-region |
| Redis | Activo | Reconstrucción automática |
| SQS/SNS | Activo | Servicio gestionado |
| S3 | Activo | Cross-region replication |
| DNS | Activo | Route 53 failover |

### Backups

| Tipo | Frecuencia | Retención | Cifrado |
|---|---|---|---|
| Aurora snapshots | Diario | 30 días | KMS |
| Aurora continuous | En tiempo real | 7 días | KMS |
| S3 versioning | Continuo | Lifecycle policy | SSE-S3 |
| EKS config | En cada deploy | Git history | N/A |
| Secrets | Rotación automática | Versión actual | KMS |

### Copia entre regiones

- Aurora: Réplica cross-region con < 1 minuto de lag
- S3: Cross-region replication configurada
- Imágenes ECR: Replicación automática

### Infrastructure as Code

- **Toda la infraestructura** está definida en Terraform
- Ambientes replicables con un comando
- Versionado en Git
- State management con S3 + DynamoDB

### Runbooks

| Escenario | Runbook | Tiempo estimado |
|---|---|---|
| Fallo de AZ | Failover automático | < 5 minutos |
| Fallo de región | Activación DR | < 1 hora |
| Corrupción de datos | Restauración desde backup | < 30 minutos |
| Ataque DDoS | WAF + CloudFront | Automático |
| Fallo del Core | Degradación elegante | Inmediato |

### Pruebas periódicas

| Prueba | Frecuencia | Responsable |
|---|---|---|
| Failover de AZ | Mensual | Equipo de operaciones |
| Restauración de backup | Trimestral | DBA |
| Simulacro DR | Semestral | Arquitecto + operaciones |
| Chaos engineering | Mensual | Equipo de plataforma |

## DNS Failover

```
www.bp-banca.com → Route 53 (Primary: sa-east-1) 
                  → Health check
                  → Si falla → Route 53 (DR: segunda región)
```

---

# Seguridad

## Modelo de seguridad

**Zero Trust:** No nos fiamos de ningún componente por defecto, ni de los internos ni de los externos. Si no está autenticado, no entra. Así de simple.

## Principios

1. **Mínimo privilegio:** Cada servicio, usuario y componente solo tiene el acceso necesario
2. **Segregación de funciones:** Nadie tiene acceso total
3. **Defensa en profundidad:** Múltiples capas de seguridad
4. **Seguridad por diseño:** Integrada desde el inicio, no como adición

## Controles por capa

### Capa de red

| Control | Implementación |
|---|---|
| TLS | En tránsito para toda comunicación |
| mTLS | Entre servicios críticos (futuro: service mesh) |
| WAF | CloudFront WAF con reglas OWASP |
| Rate limiting | API Gateway + ALB |
| DDoS protection | CloudFront + AWS Shield |
| Private subnets | Todos los microservicios en subredes privadas |
| Network segmentation | Por zona de confianza (pública, DMZ, privada) |

### Capa de aplicación

| Control | Implementación |
|---|---|
| OAuth 2.0 / OIDC | Autenticación estándar |
| PKCE | Protección contra interpelación |
| RBAC / ABAC | Control de acceso por rol y atributos |
| Input validation | Validación en cada capa |
| Output encoding | Protección XSS |
| CSP | Content Security Policy en SPA |
| CORS | Configuración restrictiva |

### Capa de datos

| Control | Implementación |
|---|---|
| Cifrado en reposo | KMS para Aurora, S3, ElastiCache |
| Cifrado en tránsito | TLS 1.2+ |
| Enmascaramiento | Datos sensibles en logs y auditoría |
| Minimización | Solo datos necesarios |
| Rotación de claves | Automática con KMS |
| Secrets Manager | Contraseñas, tokens, certificados |

### Capa de infraestructura

| Control | Implementación |
|---|---|
| Hardening | AMIs hardened, Pod Security Standards |
| IAM Roles for Service Accounts | Permisos granulares por servicio |
| Network Policies | Restricción de tráfico entre pods |
| Vulnerability scanning | GuardDuty, ECR scan |
| Container scanning | En pipeline CI/CD |
| IaC scanning | Terraform plan + tfsec |

## Amenazas y mitigaciones

| Amenaza | Mitigación |
|---|---|
| Robo de token | BFF, secure storage, rotación, detección de reutilización |
| Session hijacking | HttpOnly cookies, SameSite, device binding |
| SQL injection | Prepared statements, ORM, input validation |
| XSS | CSP, output encoding, sanitización |
| CSRF | SameSite cookies, tokens CSRF |
| DDoS | WAF, CloudFront, rate limiting, Shield |
| Man-in-the-middle | TLS 1.2+, certificate pinning |
| Credential stuffing | Rate limiting, CAPTCHA, bloqueo temporal |
| Insider threat | RBAC, auditoría, segregación de funciones |
| Supply chain | SCA, SBOM, dependency scanning |

## Threat Modeling

El threat modeling lo hacemos para los flujos críticos del sistema, así que nos vamos a enfocar en los que realmente importan:

1. Autenticación y autorización
2. Transferencias
3. Onboarding/KYC
4. Integración con Core
5. Integración interbancaria

### STRIDE por flujo

| Flujo | Spoofing | Tampering | Repudiation | Info Disclosure | DoS | Elevation |
|---|---|---|---|---|---|---|
| Auth | Alto | Medio | Bajo | Alto | Medio | Bajo |
| Transfer | Alto | Alto | Bajo | Alto | Alto | Bajo |
| KYC | Medio | Medio | Bajo | Alto | Bajo | Bajo |
| Core | Medio | Alto | Bajo | Alto | Alto | Bajo |

## Gestión de vulnerabilidades

| Fase | Herramienta | Acción |
|---|---|---|
| Desarrollo | SAST (SonarQube) | Análisis estático en IDE y CI |
| Dependencias | SCA (Snyk/Dependabot) | Alertas de vulnerabilidades |
| Infraestructura | IaC scan (tfsec) | Validación de Terraform |
| Contenedores | ECR scan | Escaneo de imágenes |
| Runtime | GuardDuty | Detección de anomalías |
| Penetration testing | Anual | Pruebas externas |

## Estándares de seguridad

| Estándar | Aplicación |
|---|---|
| ISO 27001 | Gestión de seguridad de la información |
| NIST CSF | Framework de ciberseguridad |
| CIS Controls | Controles de seguridad prioritarios |
| OWASP ASVS | Estándares de verificación de seguridad de aplicaciones |
| OWASP MASVS | Estándares de seguridad de apps móviles |
| OWASP API Security Top 10 | Seguridad de APIs |
| OAuth 2.0 Security BCP | Mejores prácticas de OAuth |
| AML/KYC | Prevención de lavado de dinero |

## Backups inmutables

- Backups de Aurora con Object Lock en S3
- No eliminables durante período de retención
- Cifrados con KMS dedicado
- Acceso solo mediante proceso autorizado

---

# Observabilidad

## Pilares

| Pilar | Herramienta | Descripción |
|---|---|---|
| Logs | CloudWatch Logs | Registro de eventos de cada servicio |
| Métricas | CloudWatch Metrics + Grafana | Indicadores de rendimiento y negocio |
| Trazas distribuidas | AWS X-Ray / OpenTelemetry | Seguimiento de requests entre servicios |
| Seguridad | SIEM (CloudWatch + GuardDuty) | Detección de amenazas |

## Identificadores de trazabilidad

Cada operación que entra al sistema lleva consigo estos identificadores, que son clave para poder hacer el seguimiento de principio a fin:

| ID | Propósito | Ejemplo |
|---|---|---|
| Correlation ID | Agrupa todos los eventos de una operación | `corr-uuid-1234` |
| Transaction ID | Identifica la transacción financiera | `txn-uuid-5678` |
| Idempotency Key | Previene duplicados | `idem-uuid-9012` |
| Trace ID | Trazabilidad distributed tracing | `Root=1-abc-def;Parent=xyz;Sampled=1` |
| Referencia pseudonimizada | Identificador del usuario sin PII | `usr-hash-3456` |
| Canal | Origen de la operación | `web`, `mobile`, `api` |

## Métricas de negocio

| Métrica | Descripción | Umbral de alerta |
|---|---|---|
| Transferencias exitosas | Total de transferencias completadas | < 95% de éxito |
| Duplicados detectados | Intentos de duplicación | > 1% del total |
| Tiempo de procesamiento | Latencia promedio de transferencia | > 10 segundos |
| Transferencias pendientes | En estado PENDING_EXTERNAL | > 5% del total |
| Rechazos antifraude | Transferencias bloqueadas por riesgo | > 10% del total |
| Fallos de notificación | Emails/push no enviados | > 5% del total |
| Onboarding completados | KYC exitosos vs. iniciados | < 80% de conversión |

## Métricas técnicas

| Métrica | Descripción | Umbral de alerta |
|---|---|---|
| Latencia P50/P95/P99 | Tiempo de respuesta por endpoint | P99 > 2s (consultas), > 10s (transfer) |
| Tasa de errores | HTTP 5xx / total requests | > 1% |
| Disponibilidad | Uptime del servicio | < 99.95% |
| Saturación | CPU, memoria, conexiones | > 80% |
| Profundidad de cola | Mensajes en SQS | > 100 |
| Edad de cola | Mensaje más antiguo | > 5 minutos |
| Cache hit ratio | Aciertos de Redis | < 70% |
| Conexiones al Core | Llamadas activas | > 80% del pool |
| Circuit breaker | Estado (Open/Half-Open) | Open por > 1 minuto |
| Base de datos | Conexiones activas, locks | > 80% del pool |
| Fallos de autenticación | Intentos fallidos por usuario | > 5 en 5 minutos |

## Dashboards

| Dashboard | Audiencia | Contenido |
|---|---|---|
| Operaciones de negocio | Gerencia | Transferencias, pagos, onboarding |
| Rendimiento técnico | Desarrolladores | Latencia, errores, throughput |
| Seguridad | Equipo de seguridad | Alertas, anomalías, accesos |
| Infraestructura | Ops | CPU, memoria, disco, red |
| Costos | FinOps | Costo por servicio, tendencias |

## Alertas críticas

| Alerta | Condición | Acción |
|---|---|---|
| Duplicados no controlados | > 0 transferencias duplicadas | Investigación inmediata |
| DLQ creciente | > 10 mensajes en DLQ | Revisión de consumidores |
| Auditoría degradada | Diferencia > 0.1% entre generados y procesados | Intervención |
| Core caído | Circuit breaker abierto > 5 minutos | Degradación + alerta |
| Anomalías de seguridad | GuardDuty findings high/critical | Investigación inmediata |
| Fallo de autenticación | > 10 fallos en 5 minutos (mismo usuario) | Bloqueo temporal |

## Integración SIEM

```
Microservicios → CloudWatch Logs → CloudWatch Insights → SIEM
                                      ↓
                               GuardDuty → Security Hub
                                      ↓
                               SNS → Alertas
```

## Observabilidad de costos

| Métrica | Herramienta |
|---|---|
| Costo por servicio | AWS Cost Explorer + tags |
| Costo por transacción | Cálculo custom |
| Tendencia mensual | AWS Budgets |
| Alerta de presupuesto | AWS Budgets → SNS |

---

# DevSecOps

## Pipeline de CI/CD

```
┌─────────────────────────────────────────────────────────────┐
│                      PIPELINE CI/CD                         │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  1. Lint                →  8. SBOM (Software Bill of Materials) │
│  2. Pruebas unitarias   →  9. Firma de imagen              │
│  3. SAST                → 10. Pruebas de integración       │
│  4. SCA                 → 11. DAST                         │
│  5. Secretos            → 12. Quality gate                  │
│  6. IaC scan            → 13. Publicación a ECR            │
│  7. Container scan      → 14. Despliegue (GitOps)          │
│                          → 15. Validación post-deploy       │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

## Herramientas por fase

| Fase | Herramienta | Descripción |
|---|---|---|
| Lint | ESLint, golangci-lint | Análisis de estilo de código |
| Pruebas unitarias | Jest, JUnit, pytest | Cobertura mínima 80% |
| SAST | SonarQube, Semgrep | Análisis de código estático |
| SCA | Snyk, Dependabot | Vulnerabilidades en dependencias |
| Secretos | GitLeaks, truffleHog | Detección de secretos en código |
| IaC scan | tfsec, Checkov | Validación de Terraform |
| Container scan | Trivy, ECR scan | Vulnerabilidades en imágenes |
| SBOM | Syft | Inventario de componentes |
| Firma | Cosign | Firma de imágenes OCI |
| Integración | Postman, pytest | Tests de API |
| DAST | OWASP ZAP | Pruebas de seguridad dinámicas |
| Quality gate | SonarQube | Umbral de calidad mínimo |
| Publicación | ECR | Registro de imágenes |
| Despliegue | Argo CD | GitOps |
| Post-deploy | Health checks, smoke tests | Validación de integridad |

## Shift-left

La idea del shift-left es que la seguridad y la calidad no son algo que se revisa al final, sino que se van controlando desde la primera línea de código. Cuanto antes detectás un problema, menos cuesta arreglarlo.

| Etapa | Acción |
|---|---|
| IDE | Extensions de linting y SAST |
| Pre-commit | GitLeaks, linting |
| Pre-push | Unit tests, lint |
| CI | Pipeline completo |
| Registro | Container scan, SBOM |

## Gestión de secretos

| Qué | Dónde | Nunca |
|---|---|---|
| API keys | AWS Secrets Manager | .env en Git |
| Contraseñas | AWS Secrets Manager | Código fuente |
| Certificados | AWS Certificate Manager | Archivos planos |
| Tokens | AWS Secrets Manager + KMS | Logs |
| Variables de configuración no sensible | .env (referencias) | Valores reales en .env |

### Rotación

| Secret | Frecuencia | Método |
|---|---|---|
| Database passwords | 90 días | Automática con Secrets Manager |
| API keys | Según proveedor | Automática o manual |
| Certificados TLS | Antes de expiración | ACM automático |
| JWT signing keys | 30 días | Automática |

## Promoción de ambientes

La idea acá es simple: cada ambiente tiene sus propias reglas de quién puede desplegar y cuántas aprobaciones se necesitan. No es lo mismo un push a dev que llevar algo a producción.

| Ambiente | Despliegue | Aprobación |
|---|---|---|
| Development | Automático | Ninguna (push a main) |
| QA | Automático | Ninguna (post-merge) |
| Staging | Manual | 1 aprobación |
| Certification | Manual | 2 aprobaciones |
| Production | Manual | 2 aprobaciones + window |

### Separación de funciones

| Rol | Ambientes | Acciones |
|---|---|---|
| Developer | Dev, QA | Push, merge |
| Tech Lead | Staging | Aprobar despliegue |
| Architect | Certification | Aprobar cambios arquitectónicos |
| SRE | Production | Aprobar y ejecutar despliegue |

## GitOps con Argo CD

```
Git (repo infra) → Argo CD → Detecta cambio → Sync automático → Kubernetes
```

### Canary deployments

1. Desplegar nueva versión al 5% del tráfico
2. Monitorear métricas por 15 minutos
3. Si métricas OK → escalar al 100%
4. Si métricas fallan → rollback automático

### Rollback

- Automático si health check falla
- Manual desde consola Argo CD
- Basado en Git: revertir commit y push

---

# Normativa y Cumplimiento

## Regulaciones aplicables

### Ley Orgánica de Protección de Datos Personales de Ecuador (LOPDP)

| Principio | Implementación |
|---|---|
| Consentimiento | Términos claros antes de onboarding |
| Finalidad | Datos usados solo para los fines declarados |
| Minimización | Solo datos necesarios para el servicio |
| Calidad | Datos actualizados, mecanismo de corrección |
| Seguridad | Cifrado, acceso restringido, auditoría |
| Responsabilidad | Evaluación de impacto de privacidad |
| Transferencias internacionales | Evaluación legal de residencia de datos |

### Código Orgánico Monetario y Financiero

| Requisito | Implementación |
|---|---|
| Registro de operaciones | Auditoría append-only, WORM |
| Notificación de movimientos | Sistema de notificaciones dual (correo + push) |
| Control de transacciones | Límites, antifraude, monitoreo |
| Reserva de información | Acceso restringido, enmascaramiento |

### Normativa financiera específica

| Aspecto | Cumplimiento |
|---|---|
| KYC (Know Your Customer) | Onboarding con verificación documental y biométrica |
| AML (Anti-Money Laundering) | Listas restrictivas, monitoreo de patrones |
| CFT (Combating Financing of Terrorism) | Verificación PEP, listas internacionales |
| Retención de registros | Políticas por tipo de registro |

## Estándares de seguridad

### ISO/IEC 27001

| Dominio | Aplicación |
|---|---|
| Organización | Política de seguridad, roles y responsabilidades |
| Personas | Capacitación, concientización |
| Activos | Clasificación de datos, gestión de activos |
| Controles | Medidas de seguridad documentadas |
| Operaciones | Gestión de incidentes, continuidad |
| Cumplimiento | Auditorías, revisiones periódicas |

### NIST Cybersecurity Framework

| Función | Actividades |
|---|---|
| Identificar | Asset management, risk assessment |
| Proteger | Access control, data security, maintenance |
| Detectar | Monitoring, anomaly detection |
| Responder | Response planning, communications |
| Recuperar | Recovery planning, improvements |

### CIS Controls

| Nivel | Controles |
|---|---|
| Básico | Inventory, controlled access, secure config |
| Organizacional | Training, incident response |
| Technical | Vulnerability management, penetration testing |

### OWASP

| Estándar | Aplicación |
|---|---|
| ASVS | Verificación de seguridad de aplicaciones web |
| MASVS | Verificación de seguridad de apps móviles |
| API Security Top 10 | Protección contra las 10 amenazas más comunes |

### OAuth 2.0 Security BCP

| Recomendación | Implementación |
|---|---|
| Usar PKCE | Authorization Code + PKCE |
| No usar Implicit Flow | Solo Authorization Code |
| Tokens opacos | Introspection en lugar de JWT self-contained |
| Refresh token rotation | Rotación con detección de reutilización |
| State parameter | Protección contra CSRF |

## Evaluación de impacto biométrico

| Pregunta | Respuesta |
|---|---|
| ¿Se almacenan imágenes? | No, solo resultado (match/no-match) |
| ¿Se almacenan plantillas? | No, solo hash del resultado |
| ¿Consentimiento explícito? | Sí, antes de captura |
| ¿Retención mínima? | Eliminación automática según política |
| ¿Acceso restringido? | Solo servicio autorizado |
| ¿Revisión manual? | Solo excepcional, bajo sospecha |

## PCI DSS

De momento esto queda **fuera del alcance directo**, porque no estamos procesando tarjetas de crédito ni débito. Ahora bien, si en el futuro se llegara a agregar esa funcionalidad, vamos a tener que sentarnos a evaluar el cumplimiento de PCI DSS a fondo.

## Auditorías

| Tipo | Frecuencia | Responsable |
|---|---|---|
| Interna de seguridad | Trimestral | Equipo de seguridad |
| Externa de cumplimiento | Anual | Auditor externo |
| Penetration testing | Anual | Empresa especializada |
| Revisión de código | Continua | SAST/SCA en pipeline |
| Revisión de infraestructura | Mensual | Equipo de plataforma |

---

# Estimación de Costos

## Metodología

Acá hacemos una estimación **cualitativa** por rubros, tomando como base los servicios de AWS que seleccionamos y el volumen esperado del MVP: 1,000 usuarios, unos 100 concurrentes y entre 3 y 5 TPS.

## Escenarios

| Escenario | Usuarios | Concurrencia | TPS | Período |
|---|---|---|---|---|
| MVP | 1,000 | 100 | 3-5 | Meses 1-6 |
| Crecimiento medio | 5,000 | 500 | 15-25 | Meses 7-18 |
| Alta demanda | 20,000+ | 2,000 | 50-100 | Meses 19+ |

## Costos mensuales estimados por rubro (MVP)

| Rubro | Servicio | Costo estimado/mes | Notas |
|---|---|---|---|
| **Cómputo** | | | |
| EKS cluster | Amazon EKS | $73 | Costo fijo del clúster |
| Nodos (3x m5.large) | EC2 | $300 | 3 nodos Multi-AZ |
| **Balanceadores** | | | |
| ALB | ALB | $25 | Un ALB + reglas |
| **Base de datos** | | | |
| Aurora PostgreSQL | Aurora | $250 | db.r5.large, Multi-AZ |
| Backups | Aurora | $30 | Snapshots diarios |
| **Caché** | | | |
| ElastiCache Redis | Redis | $100 | cache.t3.medium, réplica |
| **Mensajería** | | | |
| SQS | SQS | $5 | ~1M mensajes/mes |
| SNS | SNS | $2 | ~100K publicaciones |
| EventBridge | EventBridge | $5 | ~500K eventos |
| **Almacenamiento** | | | |
| S3 | S3 | $10 | Documentos, comprobantes |
| **Red** | | | |
| Data transfer | Data Transfer | $50 | Salida de datos |
| **Observabilidad** | | | |
| CloudWatch | CloudWatch | $50 | Logs, métricas, alarmas |
| **Seguridad** | | | |
| KMS | KMS | $10 | Claves de cifrado |
| Secrets Manager | Secrets | $5 | ~10 secretos |
| WAF | WAF | $20 | Reglas OWASP |
| **Notificaciones** | | | |
| SES | SES | $10 | ~10K emails |
| FCM | FCM | $0 | Gratuito |
| **BIOMÉTRICA** | | | |
| Proveedor biométrico | Externo | $200 | ~1K verificaciones |
| **Conectividad** | | | |
| Direct Connect | DX | $300 | Conectividad híbrida |
| **Licencias** | | | |
| Herramientas varias | Licencias | $100 | Monitoreo, CI/CD |

### Total estimado MVP

| Categoría | Costo/mes |
|---|---|
| Cómputo + Red | $748 |
| Base de datos + Caché | $380 |
| Mensajería + Almacenamiento | $72 |
| Observabilidad + Seguridad | $95 |
| Externos (biometría, DX) | $500 |
| Licencias | $100 |
| **Total** | **~$1,895/mes** |

## Escenarios de crecimiento

| Rubro | MVP | Crecimiento medio | Alta demanda |
|---|---|---|---|
| EKS + EC2 | $373 | $900 | $3,000 |
| Aurora | $280 | $600 | $2,000 |
| Redis | $100 | $250 | $800 |
| SQS/SNS/EB | $12 | $50 | $200 |
| Observabilidad | $50 | $200 | $500 |
| Externos | $500 | $1,500 | $5,000 |
| **Total** | **~$1,895** | **~$4,500** | **~$15,000** |

## FinOps

| Práctica | Implementación |
|---|---|
| Tags | Cada recurso etiquetado con servicio, ambiente, owner |
| Cost allocation | AWS Cost Explorer por tags |
| Autoscaling | HPA para pods, Auto Scaling para EC2 |
| Lifecycle policies | S3, EBS, snapshots |
| Costo por usuario | Cálculo mensual de costo / usuarios activos |
| Costo por transacción | Cálculo de costo / transacciones completadas |
| Revisión mensual | Análisis de costos y optimización |
| Reserved Instances | Evaluar RI para Aurora y EC2 en MVP estable |

## Consideraciones

Acá van algunas consideraciones importantes para tener en cuenta:

1. **No proponemos comprometernos a un consumo alto desde el inicio.** Preferimos escalar de a poco, a medida que crece la base de usuarios.
2. **Direct Connect es el rubro fijo más pesado** del presupuesto. Ya vamos a evaluar si con una VPN Site-to-Site alcanza para el MVP.
3. **Los proveedores externos** — como el de biometría y validación documental — tienen costos que varían según el uso real, así que hay que tenerlo en cuenta.
4. **Los costos de desarrollo no están incluidos** acá; estamos hablando solo de infraestructura.

---

# Riesgos

## Matriz de riesgos

| # | Riesgo | Probabilidad | Impacto | Mitigación |
|---|---|---|---|---|
| R01 | **Sobredimensionar infraestructura** | Alta | Alto | Servicios administrados, crecimiento gradual, autoscaling, revisión mensual de costos |
| R02 | **Core lento o no disponible** | Media | Crítico | Caché selectiva (nunca saldos), circuit breaker, bulkhead, degradación elegante |
| R03 | **Transferencias duplicadas** | Media | Crítico | Idempotencia multicapa (key + DB constraint + state machine), Outbox, Inbox |
| R04 | **Proveedor externo falla** | Media | Alto | Timeouts, retry con backoff, DLQ, estados pendientes, proveedor alterno |
| R05 | **Redis falla** | Baja | Medio | Fallback controlado al Core, circuit breaker, alerta automática |
| R06 | **Caída regional AWS** | Baja | Crítico | DR en segunda región, warm standby, DNS failover, pruebas periódicas |
| R07 | **Biometría fuera del país** | Media | Alto | Evaluación legal/contractual previa, residencia de datos, alternativa local |
| R08 | **Token robado o comprometido** | Media | Crítico | BFF (no exposición directa), secure storage, rotación, detección de reutilización |
| R09 | **Auditoría perdida** | Baja | Crítico | Outbox, cola dedicada, DLQ, WORM, reconciliación periódica |
| R10 | **Complejidad de microservicios** | Alta | Medio | Estándares, observabilidad centralizada, GitOps, documentación |
| R11 | **Base de datos compartida** | Media | Alto | Esquemas por dominio, ownership, credenciales separadas, integración por API/eventos |
| R12 | **EKS costoso para MVP** | Media | Medio | Sizing inicial conservador, FinOps, evaluar Fargate para servicios de baja demanda |
| R13 | **Notificación falla** | Alta | Bajo | Reintento, DLQ, proveedor alterno (SES → FCM), la transacción no se revierte |
| R14 | **Saldo inconsistente** | Baja | Crítico | Core como fuente de verdad, nunca caché funcional para saldos, consulta en tiempo real |
| R15 | **Retries en cascada** | Media | Alto | Políticas de retry configurables, jitter, límites por servicio, circuit breaker |
| R16 | **Vendor lock-in** | Media | Medio | Abstracciones en capa de infraestructura, Terraform multi-provider, estándares abiertos |
| R17 | **Regulación cambia** | Media | Alto | Capa de compliance separada, monitoreo de cambios regulatorios, arquitectura modular |
| R18 | **Equipo sin experiencia K8s** | Alta | Medio | Capacitación, documentación, GitOps simplificado, servicios administrados |
| R19 | **Datos personales expuestos** | Baja | Crítico | Cifrado, enmascaramiento, minimización, auditoría, LOPDP compliance |
| R20 | **Ataque DDoS** | Media | Alto | CloudFront + WAF + Shield, rate limiting, geo-blocking |

## Matriz de calor

```
Impacto ↑
Crítico │ R06  R08  R09  R14  R19
Alto    │ R02  R04  R07  R11  R15  R17  R20
Medio   │ R01  R05  R10  R12  R16  R18
Bajo    │ R13
        └──────────────────────────▶
          Baja   Media   Alta  Probabilidad
```

## Riesgos aceptados

| Riesgo | Razón de aceptación |
|---|---|
| R13 (Notificación falla) | La transacción no depende de la notificación |
| R16 (Vendor lock-in) | AWS es estándar en la industria, migración factible |

## Riesgos transferidos

| Riesgo | Mecanismo |
|---|---|
| R07 (Biometría fuera del país) | Contrato con proveedor que asume responsabilidad |
| R19 (Datos personales) | Seguro de ciberseguridad (evaluar) |

## Riesgos en monitoreo continuo

| Riesgo | Frecuencia de revisión |
|---|---|
| Todos | Mensual en revisión de arquitectura |
| Críticos | Semanal en standup de seguridad |
| Nuevos | Al detectar cambio en contexto |

---

# Roadmap Evolutivo

## Visión

El MVP es apenas el punto de partida. La idea es que la arquitectura esté preparada para ir incorporando nuevos dominios, APIs y eventos a medida que la plataforma bancaria digital crezca y se complete.

## Fase 1: MVP (Meses 1-6)

| Capacidad | Estado |
|---|---|
| Autenticación OAuth 2.0 | Incluido |
| Onboarding con KYC | Incluido |
| Consulta de movimientos | Incluido |
| Transferencias propias, mismo banco, interbancarias | Incluido |
| Pagos de servicios básicos | Incluido |
| Notificaciones dual (correo + push) | Incluido |
| Auditoría integral | Incluido |
| Antifraude básico | Incluido |

## Fase 2: Expansión (Meses 7-12)

| Capacidad | Dominio | Dependencias |
|---|---|---|
| Transferencias recurrentes/programadas | Transferencias | Orquestación temporal, calendario |
| Estados de cuenta descargables | Documentos | PDF generation, S3 |
| Gestión avanzada de beneficiarios | Beneficiarios | Límites, validaciones adicionales |
| Push approval (step-up) | Identidad | Integración con IdP |
| Passkeys (FIDO2) | Identidad | Soporte IdP |
| Dashboard de costos | FinOps | Cost allocation tags |

## Fase 3: Madurez (Meses 13-18)

| Capacidad | Dominio | Dependencias |
|---|---|---|
| Pagos QR | Pagos | Infraestructura física, proveedores |
| Transferencias internacionales | Transferencias | Compliance, divisas, regulación |
| Banca empresarial | Nuevo dominio | Multi-usuario, aprobaciones, RBAC avanzado |
| Doble aprobación | Transferencias | Workflow de aprobación |
| Créditos | Nuevo dominio | Scoring, regulación bancaria |
| Inversiones | Nuevo dominio | Mercados, regulación |

## Fase 4: Plataforma (Meses 19+)

| Capacidad | Dominio | Dependencias |
|---|---|---|
| Marketplace de servicios | Nuevo dominio | APIs abiertas, third-party |
| Banca como servicio (BaaS) | Plataforma | APIs externas, SDKs |
| IA/ML para antifraude | Riesgo | Modelos de ML, datos históricos |
| Chatbot / asistente virtual | Nuevo dominio | NLP, integración con soporte |
| Open Banking | Plataforma | APIs abiertas, regulación |

## Evolución arquitectónica

| Componente | MVP | Futuro |
|---|---|---|
| Base de datos | Un clúster, esquemas por dominio | Separación física para dominios críticos |
| Redis | Primaria-réplica | Clúster Multi-AZ |
| Mensajería | SQS/SNS | Evaluar Kafka para streaming |
| Service mesh | No (mTLS manual si aplica) | Istio o AWS App Mesh |
| Monitoreo | CloudWatch + Grafana | APM completo (Datadog o similar) |
| ML | No | SageMaker para antifraude |
| API Gateway | Existente | Evaluar migración a API Gateway v2 |

## Criterios de incorporación

Una nueva capacidad se incorpora al roadmap cuando se dan todas estas condiciones:

1. Es requerimiento del negocio
2. La arquitectura lo soporta sin cambio mayor
3. El costo es justificable
4. Cumple con regulaciones aplicables
5. No compromete la estabilidad del MVP

---

# Decisiones Arquitectónicas (ADRs)

## Resumen de ADRs

Acá vas a encontrar todas las decisiones arquitectónicas que tomamos para el proyecto. Cada una incluye: contexto, decisión, al menos dos fundamentos, alternativas que evaluamos, ventajas, desventajas, riesgos, mitigaciones e impacto. Son 30 ADRs que cubren desde la elección del cloud provider hasta el patrón de auditoría.

---

### ADR-001: Cloud Provider — AWS

**Contexto:** Necesitábamos elegir un cloud provider para toda la infraestructura del proyecto.  
**Decisión:** AWS (región sa-east-1).  
**Fundamentos:**
1. Madurez de servicios gestionados (EKS, Aurora, ElastiCache, SQS)
2. Costo competitivo para el volumen del MVP  

**Alternativa:** Azure. La evaluamos pero la descartamos porque la integración nativa con los servicios que ya habíamos seleccionado no era tan buena.  
**Riesgo:** Vendor lock-in. **Mitigación:** Usamos Terraform, estándares abiertos y abstracciones para no quedar atados a AWS.

---

### ADR-002: Arquitectura híbrida

**Contexto:** El Core bancario vive on-premise y no hay posibilidad de migrarlo.  
**Decisión:** Arquitectura híbrida con conectividad Direct Connect / VPN.  
**Fundamentos:**
1. El Core es un sistema legado estable que no debe modificarse
2. La nube ofrece escalabilidad y servicios gestionados  

**Alternativa:** Migración completa del Core. No era viable ni por costo ni por riesgo.

---

### ADR-003: Microservicios

**Contexto:** El sistema necesitaba desacoplamiento y escalabilidad.  
**Decisión:** Arquitectura basada en microservicios.  
**Fundamentos:**
1. Escalabilidad independiente por dominio
2. Aislamiento de fallos y despliegues  

**Alternativa:** Monolito modular. Es más simple pero no nos daba la escalabilidad que necesitábamos.

---

### ADR-004: Domain-Driven Design (DDD)

**Contexto:** Necesitábamos una estrategia clara de descomposición del dominio.  
**Decisión:** DDD con referencia a BIAN.  
**Fundamentos:**
1. Alinea código, datos y responsabilidades
2. BIAN proporciona una taxonomía bancaria probada  

---

### ADR-005: Backend for Frontend (BFF)

**Contexto:** Web y móvil tienen necesidades bastante diferentes entre sí.  
**Decisión:** BFF separados por canal.  
**Fundamentos:**
1. Adaptan las respuestas según el canal
2. Reducen el acoplamiento y la exposición innecesaria  

---

### ADR-006: React + Microfrontends (Web)

**Contexto:** Necesitábamos una SPA para el canal web.  
**Decisión:** React con microfrontends.  
**Fundamentos:**
1. Independencia de dominios y equipos
2. Ecosistema maduro y comunidad amplia  

**Alternativa:** Angular. Lo evaluamos pero descartamos porque la flexibilidad para MFE era menor.

---

### ADR-007: Flutter (Móvil)

**Contexto:** Necesitábamos una app multiplataforma.  
**Decisión:** Flutter.  
**Fundamentos:**
1. Base común para iOS/Android con rendimiento nativo
2. Ecosistema maduro de biometría y almacenamiento seguro  

**Alternativa:** React Native. La evaluamos pero Flutter nos ofrece mejor control visual y rendimiento.

---

### ADR-008: OAuth 2.0 / OIDC + PKCE

**Contexto:** Necesitábamos un estándar de autenticación robusto.  
**Decisión:** Authorization Code Flow + PKCE.  
**Fundamentos:**
1. Seguro para SPA y móvil (no expone tokens)
2. Recomendado por OAuth 2.0 Security BCP  

**Alternativa:** Implicit Flow. Está deprecated y es menos seguro.

---

### ADR-009: Tokens opacos

**Contexto:** Teníamos que decidir el formato de los tokens.  
**Decisión:** Tokens opacos con introspection.  
**Fundamentos:**
1. No expone información sensible en el token
2. Permite revocación inmediata  

---

### ADR-010: SQS/SNS sobre Kafka

**Contexto:** Necesitábamos mensajería asíncrona.  
**Decisión:** Amazon SQS + SNS/EventBridge.  
**Fundamentos:**
1. Menor costo y operación para 3 TPS
2. DLQ, reintentos y escalabilidad administrados por AWS  

**Alternativa:** Kafka. Lo dejamos reservado para streaming futuro de alto volumen.

---

### ADR-011: Redis (ElastiCache)

**Contexto:** Necesitábamos una caché distribuida.  
**Decisión:** ElastiCache Redis Multi-AZ.  
**Fundamentos:**
1. Estructuras de datos ricas (strings, hashes, lists, sets)
2. Persistencia y replicación nativas  

**Alternativa:** Memcached. Tiene menos funcionalidades y no nos cerraba.

---

### ADR-012: Cache-aside

**Contexto:** Necesitábamos definir la estrategia de caché.  
**Decisión:** Cache-aside con invalidación por eventos.  
**Fundamentos:**
1. Solo se cachea lo que se solicita (lazy loading)
2. Si Redis falla, tenemos un fallback natural al Core  

---

### ADR-013: Aurora PostgreSQL

**Contexto:** Necesitábamos una base de datos relacional robusta.  
**Decisión:** Amazon Aurora PostgreSQL Multi-AZ.  
**Fundamentos:**
1. Rendimiento superior a PostgreSQL estándar
2. Alta disponibilidad nativa con failover automático  

---

### ADR-014: Ownership por esquema

**Contexto:** Múltiples servicios comparten un mismo clúster de base de datos.  
**Decisión:** Esquemas separados por dominio, con credenciales dedicadas.  
**Fundamentos:**
1. Equilibrio entre costo y separación
2. Ningún servicio lee tablas de otro dominio  

---

### ADR-015: Saga orquestada

**Contexto:** Las transferencias requieren coordinación multi-paso.  
**Decisión:** Saga orquestada.  
**Fundamentos:**
1. Centraliza el estado y la trazabilidad
2. Es más controlable que coreografía para el dominio financiero  

---

### ADR-016: Outbox/Inbox

**Contexto:** Necesitábamos consistencia entre el dominio y la mensajería.  
**Decisión:** Transactional Outbox + Inbox Pattern.  
**Fundamentos:**
1. Garantiza la publicación de eventos
2. Deduplicación en los consumidores  

---

### ADR-017: Idempotencia multicapa

**Contexto:** Las transferencias deben ser idempotentes.  
**Decisión:** Idempotencia en 8 capas.  
**Fundamentos:**
1. Protección contra duplicados en cada capa del sistema
2. Garantía end-to-end de no duplicación  

---

### ADR-018: Auditoría append-only

**Contexto:** La regulación exige un registro inmutable de auditoría.  
**Decisión:** Append-only + WORM.  
**Fundamentos:**
1. Cumplimiento normativo
2. Integridad de los registros  

---

### ADR-019: EKS

**Contexto:** Necesitábamos orquestación de contenedores.  
**Decisión:** Amazon EKS.  
**Fundamentos:**
1. Kubernetes administrado, menor carga operativa para el equipo
2. Multi-AZ nativo, auto-healing  

---

### ADR-020: Terraform + Argo CD

**Contexto:** Necesitábamos Infrastructure as Code y GitOps.  
**Decisión:** Terraform para infraestructura, Argo CD para despliegues.  
**Fundamentos:**
1. Terraform es estándar multi-cloud
2. Argo CD ofrece despliegue declarativo y rollback sencillo  

---

### ADR-021: Canary deployments

**Contexto:** Necesitábamos un mecanismo de despliegue seguro.  
**Decisión:** Canary con monitoreo automático.  
**Fundamentos:**
1. Reduce el riesgo de despliegues a producción
2. Rollback automático si las métricas no están bien  

---

### ADR-022: Multi-AZ

**Contexto:** Necesitábamos alta disponibilidad real.  
**Decisión:** Multi-AZ para todos los servicios críticos.  
**Fundamentos:**
1. Tolerancia a fallo de zona de disponibilidad
2. Failover automático  

---

### ADR-023: DR warm standby

**Contexto:** Necesitábamos un plan de recuperación ante desastres.  
**Decisión:** Warm standby en segunda región.  
**Fundamentos:**
1. RTO de 1 hora es factible
2. Costo razonable comparado con cold standby  

---

### ADR-024: CloudWatch + Grafana

**Contexto:** Necesitábamos observabilidad completa del sistema.  
**Decisión:** CloudWatch (logs, métricas) + Grafana (dashboards).  
**Fundamentos:**
1. CloudWatch es nativo de AWS y se integra directo
2. Grafana para visualización avanzada y dashboards personalizados  

---

### ADR-025: SES + FCM

**Contexto:** Necesitábamos 2 canales de notificación.  
**Decisión:** Amazon SES (correo) + Firebase Cloud Messaging (push).  
**Fundamentos:**
1. SES: costo bajo, soporta alto volumen
2. FCM: gratuito y multiplataforma  

---

### ADR-026: Biometría externa

**Contexto:** El onboarding requiere reconocimiento facial.  
**Decisión:** Proveedor externo (AWS Rekognition o Azure Face API).  
**Fundamentos:**
1. Liveness detection ya maduro y probado
2. No tiene sentido construir infraestructura biométrica propia  

---

### ADR-027: Antifraude con scoring

**Contexto:** Necesitábamos un sistema de detección de fraude.  
**Decisión:** Motor de reglas + scoring.  
**Fundamentos:**
1. Evaluación en tiempo real
2. Decisiones auditables y trazables  

---

### ADR-028: REST + Eventos

**Contexto:** Necesitábamos definir la estrategia de comunicación entre servicios.  
**Decisión:** REST síncrono para consultas, eventos asíncronos para procesos secundarios.  
**Fundamentos:**
1. REST: simple, ampliamente soportado
2. Eventos: desacoplamiento para auditoría y notificaciones  

---

### ADR-029: OpenAPI/AsyncAPI

**Contexto:** Necesitábamos definir contratos de API claros.  
**Decisión:** OpenAPI para REST, AsyncAPI para eventos.  
**Fundamentos:**
1. Son estándares ampliamente adoptados
2. Permiten generación de código y mocks  

---

### ADR-030: WORM para auditoría

**Contexto:** Los registros de auditoría deben ser inmutables.  
**Decisión:** WORM (Write Once Read Many).  
**Fundamentos:**
1. Cumplimiento de retención regulatoria
2. Integridad de la evidencia  

---

## Plantilla ADR

Si necesitás crear un ADR nuevo, esta es la plantilla que usamos:

```markdown
# ADR-NNN: [Título]

**Fecha:** YYYY-MM-DD
**Estado:** Aceptado / Propuesto / Obsoleto
**Decisor:** [Rol]

## Contexto
[Descripción del problema]

## Decisión
[Qué se decidió]

## Fundamentos
1. [Fundamento 1]
2. [Fundamento 2]

## Alternativas evaluadas
- [Alternativa 1]: [Por qué se descartó]
- [Alternativa 2]: [Por qué se descartó]

## Ventajas
- [Ventaja 1]
- [Ventaja 2]

## Desventajas
- [Desventaja 1]
- [Desventaja 2]

## Riesgos
- [Riesgo 1]: [Mitigación]

## Impacto
- [Impacto en la arquitectura]
```

---

# Trazabilidad

La trazabilidad es clave para que no se nos escape nada. Acá mapeamos cada requerimiento con los componentes que lo implementan, los diagramas que lo representan y las decisiones arquitectónicas (ADRs) que lo respaldan. Si necesitás verificar que un requerimiento esté cubierto, o querés saber qué ADRs afectan un dominio específico, esta es la sección.

## Matriz completa

| ID | Requerimiento | Componente | Diagrama | ADR |
|---|---|---|---|---|
| REQ-001 | Histórico de movimientos | svc_movimientos, cache_adapter, Core | Contenedor, Componente | ADR-012 |
| REQ-002 | Transferencias propias | svc_orquestador, CoreAdapter | Componente | ADR-015 |
| REQ-003 | Transferencias interbancarias | interbank_adapter | Componente | ADR-015 |
| REQ-004 | Pagos servicios básicos | svc_pagos | Contenedor | - |
| REQ-005 | Datos desde Core | svc_cuentas, CoreAdapter | Contenedor, Componente | ADR-002 |
| REQ-006 | Datos complementarios | svc_adaptador | Contenedor | ADR-002 |
| REQ-007 | Notificación correo | notif_publisher, SES | Contenedor | ADR-025 |
| REQ-008 | Notificación push | notif_publisher, FCM | Contenedor | ADR-025 |
| REQ-009 | SPA web | SPA React | Contenedor | ADR-006 |
| REQ-010 | App móvil | Flutter | Contenedor | ADR-007 |
| REQ-011 | Autenticación OAuth | svc_idp | Contenedor | ADR-008 |
| REQ-012 | Onboarding facial | svc_facial | Contenedor | ADR-026 |
| REQ-013 | Biometría post-onboarding | svc_sesiones | Contenedor | ADR-008 |
| REQ-014 | Auditoría de acciones | svc_audit | Contenedor | ADR-018 |
| REQ-015 | DB auditoría WORM | svc_audit, PostgreSQL | Componente | ADR-030 |
| REQ-016 | Persistencia frecuentes | cache_adapter, Redis | Contenedor | ADR-011 |
| REQ-017 | API Gateway | api_gw | Contenedor | - |
| REQ-018 | 3+ servicios principales | microservicios | Contenedor | ADR-003 |
| REQ-019 | Alta disponibilidad | EKS Multi-AZ | Contenedor | ADR-022 |
| REQ-020 | Tolerancia a fallos | circuit_breaker | Componente | - |
| REQ-021 | DR | segunda región | - | ADR-023 |
| REQ-022 | Seguridad | todos | - | ADR-030 |
| REQ-023 | Monitoreo | CloudWatch, Grafana | - | ADR-024 |
| REQ-024 | Auto-healing | EKS | Contenedor | ADR-019 |
| REQ-025 | Excelencia operativa | DevSecOps | - | ADR-020 |
| REQ-026 | Normativa | todos | - | - |
| REQ-027 | Cloud baja latencia | AWS sa-east-1 | - | ADR-001 |
| REQ-028 | Desacoplamiento | microservicios, eventos | - | ADR-003 |
| REQ-029 | Justificación decisiones | ADRs | - | ADR-001 a ADR-030 |
| REQ-030 | Diagramas C4 | diagrams/ | - | - |

## Trazabilidad por dominio

Acá agrupamos todo por dominio, así podés ver de un vistazo qué requerimientos, componentes y ADRs corresponden a cada área del sistema.

| Dominio | Requerimientos | Componentes | ADRs |
|---|---|---|---|
| Identidad y Acceso | REQ-011, REQ-013 | svc_idp, svc_sesiones | ADR-008, ADR-009 |
| Clientes | REQ-006 | svc_perfil, svc_adaptador | ADR-002 |
| Productos y Cuentas | REQ-005 | svc_cuentas, svc_saldos | ADR-012 |
| Movimientos | REQ-001 | svc_movimientos, svc_estados | ADR-012 |
| Beneficiarios | - | svc_benef | - |
| Transferencias | REQ-002, REQ-003 | svc_orquestador, saga, outbox | ADR-015, ADR-016, ADR-017 |
| Pagos | REQ-004 | svc_pagos | - |
| Onboarding | REQ-012 | svc_kyc, svc_facial | ADR-026 |
| Antifraude | - | svc_antifraude | ADR-027 |
| Notificaciones | REQ-007, REQ-008 | notif_publisher | ADR-025 |
| Auditoría | REQ-014, REQ-015 | svc_audit | ADR-018, ADR-030 |
| Documentos | - | doc_generator | - |
| BFF | REQ-009, REQ-010 | bff_web, bff_mobile | ADR-005 |

---

# Glosario

En este documento vas a encontrar todos los términos técnicos que usamos a lo largo de la arquitectura. Si te cruzás con una sigla o concepto que no conocés, acá seguro lo encontrás. Está ordenado alfabéticamente para que sea fácil de buscar.

| Término | Definición |
|---|---|
| **ACL** | Anti-Corruption Layer — Capa que protege el dominio de modelos legados |
| **ADR** | Architecture Decision Record — Documento que registra una decisión arquitectónica |
| **AML** | Anti-Money Laundering — Prevención de lavado de dinero |
| **ALB** | Application Load Balancer — Balanceador de carga de aplicación |
| **API Gateway** | Punto de entrada único para APIs con rate limiting, auth y routing |
| **ASVS** | Application Security Verification Standard — OWASP |
| **BFF** | Backend for Frontend — Backend dedicado por canal |
| **BIAN** | Banking Industry Architecture Network — Estándar bancario |
| **Bulkhead** | Patrón de aislamiento de fallos por recurso |
| **C4 Model** | Modelo de arquitectura por niveles (Contexto, Contenedores, Componentes, Código) |
| **Circuit Breaker** | Patrón que bloquea llamadas cuando un servicio falla |
| **CQRS** | Command Query Responsibility Segregation — Separación lectura/escritura |
| **DAST** | Dynamic Application Security Testing |
| **DDD** | Domain-Driven Design — Diseño orientado a dominios |
| **DLQ** | Dead Letter Queue — Cola para mensajes no procesados |
| **DR** | Disaster Recovery — Recuperación ante desastres |
| **EKS** | Elastic Kubernetes Service — Kubernetes administrado de AWS |
| **EventBridge** | Bus de eventos de AWS |
| **FinOps** | Prácticas de optimización de costos en cloud |
| **HA** | High Availability — Alta disponibilidad |
| **HPA** | Horizontal Pod Autoscaler |
| **Idempotencia** | Propiedad donde múltiples ejecuciones producen el mismo resultado |
| **Inbox Pattern** | Patrón de deduplicación de eventos recibidos |
| **KYC** | Know Your Customer — Conoce a tu cliente |
| **LOPDP** | Ley Orgánica de Protección de Datos Personales |
| **mTLS** | Mutual TLS — Autenticación bidireccional |
| **MFE** | Microfrontends — Arquitectura de frontend modular |
| **NIST CSF** | NIST Cybersecurity Framework |
| **OAuth 2.0** | Estándar de autorización |
| **OIDC** | OpenID Connect — Capa de identidad sobre OAuth 2.0 |
| **One-shot** | Operación que se ejecuta una sola vez |
| **Outbox Pattern** | Patrón para garantizar publicación de eventos |
| **OWASP** | Open Web Application Security Project |
| **PDB** | PodDisruptionBudget |
| **PKCE** | Proof Key for Code Exchange — Protección para Authorization Code |
| **RBAC** | Role-Based Access Control — Control de acceso por roles |
| **RPO** | Recovery Point Objective — Máxima pérdida de datos aceptable |
| **RTO** | Recovery Time Objective — Máximo tiempo de inactividad aceptable |
| **SAST** | Static Application Security Testing |
| **SCA** | Software Composition Analysis |
| **SIEM** | Security Information and Event Management |
| **SPA** | Single Page Application |
| **Step-up** | Autenticación adicional para operaciones de riesgo |
| **Terraform** | Herramienta de Infrastructure as Code |
| **WAF** | Web Application Firewall |
| **WORM** | Write Once Read Many — Inmutabilidad de datos |

---

# Referencias

Acá juntamos todos los recursos, estándares y herramientas que nos sirvieron de base para diseñar la arquitectura. Si querés profundizar en algún tema o necesitás validar alguna decisión, estos son los puntos de partida.

## Estándares y frameworks

| Referencia | URL | Uso |
|---|---|---|
| BIAN Service Landscape | https://www.bian.org | Taxonomía de servicios bancarios |
| C4 Model | https://c4model.com | Modelo de arquitectura |
| OWASP ASVS | https://owasp.org/www-project-application-security-verification-standard/ | Seguridad de aplicaciones web |
| OWASP MASVS | https://owasp.org/www-project-mobile-application-security/ | Seguridad de apps móviles |
| OWASP API Security Top 10 | https://owasp.org/API-Security/ | Seguridad de APIs |
| NIST CSF | https://www.nist.gov/cyberframework | Framework de ciberseguridad |
| ISO/IEC 27001 | https://www.iso.org/iso-27001-information-security.html | Gestión de seguridad |
| CIS Controls | https://www.cisecurity.org/controls | Controles de seguridad |
| OAuth 2.0 | https://oauth.net/2/ | Estándar de autorización |
| OAuth 2.0 Security BCP | https://datatracker.ietf.org/doc/html/rfc9700 | Mejores prácticas OAuth |
| OpenID Connect | https://openid.net/connect/ | Estándar de identidad |

## Cloud

Las referencias de AWS que nos ayudaron a tomar decisiones sobre infraestructura y servicios gestionados.

| Referencia | URL | Uso |
|---|---|---|
| AWS Global Infrastructure | https://aws.amazon.com/about-aws/global-infrastructure/ | Regiones y AZ |
| AWS Well-Architected Framework | https://aws.amazon.com/architecture/well-architected/ | Mejores prácticas AWS |
| AWS EKS | https://aws.amazon.com/eks/ | Kubernetes administrado |
| AWS Aurora | https://aws.amazon.com/rds/aurora/ | Base de datos |
| AWS ElastiCache | https://aws.amazon.com/elasticache/ | Caché |

## Regulaciones

La normativa que aplicamos para que todo cumpla con la legislación vigente en Ecuador.

| Referencia | Uso |
|---|---|
| Ley Orgánica de Protección de Datos Personales de Ecuador | Protección de datos |
| Código Orgánico Monetario y Financiero | Regulación financiera |
| Normativa AML/KYC | Prevención de lavado de dinero |

## Patrones

Los libros y frameworks de patrones que nos guiaron para tomar las decisiones de diseño.

| Referencia | Uso |
|---|---|
| Enterprise Integration Patterns | Patrones de integración |
| Microservices Patterns (Chris Richardson) | Patrones de microservicios |
| Domain-Driven Design (Eric Evans) | DDD |
| Release It! (Michael Nygard) | Patrones de resiliencia |

## Herramientas

Las herramientas que usamos en el día a día del proyecto para desarrollo, despliegue y seguridad.

| Herramienta | URL | Uso |
|---|---|---|
| Draw.io | https://app.diagrams.net | Diagramas |
| Terraform | https://www.terraform.io | Infrastructure as Code |
| Argo CD | https://argoproj.github.io/cd/ | GitOps |
| SonarQube | https://www.sonarsource.com | SAST |
| Trivy | https://trivy.dev | Container scanning |

---

