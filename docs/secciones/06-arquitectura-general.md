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
