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
