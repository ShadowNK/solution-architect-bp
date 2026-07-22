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
