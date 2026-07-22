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
