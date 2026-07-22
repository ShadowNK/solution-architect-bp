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
