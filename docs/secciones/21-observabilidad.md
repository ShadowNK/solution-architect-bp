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
