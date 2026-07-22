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
