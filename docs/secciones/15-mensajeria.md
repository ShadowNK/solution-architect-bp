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
