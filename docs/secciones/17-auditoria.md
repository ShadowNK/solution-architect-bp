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
