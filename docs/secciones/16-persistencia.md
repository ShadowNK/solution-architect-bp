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
