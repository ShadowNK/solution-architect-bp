# Trazabilidad

La trazabilidad es clave para que no se nos escape nada. Acá mapeamos cada requerimiento con los componentes que lo implementan, los diagramas que lo representan y las decisiones arquitectónicas (ADRs) que lo respaldan. Si necesitás verificar que un requerimiento esté cubierto, o querés saber qué ADRs afectan un dominio específico, esta es la sección.

## Matriz completa

| ID | Requerimiento | Componente | Diagrama | ADR |
|---|---|---|---|---|
| REQ-001 | Histórico de movimientos | svc_movimientos, cache_adapter, Core | Contenedor, Componente | ADR-012 |
| REQ-002 | Transferencias propias | svc_orquestador, CoreAdapter | Componente | ADR-015 |
| REQ-003 | Transferencias interbancarias | interbank_adapter | Componente | ADR-015 |
| REQ-004 | Pagos servicios básicos | svc_pagos | Contenedor | - |
| REQ-005 | Datos desde Core | svc_cuentas, CoreAdapter | Contenedor, Componente | ADR-002 |
| REQ-006 | Datos complementarios | svc_adaptador | Contenedor | ADR-002 |
| REQ-007 | Notificación correo | notif_publisher, SES | Contenedor | ADR-025 |
| REQ-008 | Notificación push | notif_publisher, FCM | Contenedor | ADR-025 |
| REQ-009 | SPA web | SPA React | Contenedor | ADR-006 |
| REQ-010 | App móvil | Flutter | Contenedor | ADR-007 |
| REQ-011 | Autenticación OAuth | svc_idp | Contenedor | ADR-008 |
| REQ-012 | Onboarding facial | svc_facial | Contenedor | ADR-026 |
| REQ-013 | Biometría post-onboarding | svc_sesiones | Contenedor | ADR-008 |
| REQ-014 | Auditoría de acciones | svc_audit | Contenedor | ADR-018 |
| REQ-015 | DB auditoría WORM | svc_audit, PostgreSQL | Componente | ADR-030 |
| REQ-016 | Persistencia frecuentes | cache_adapter, Redis | Contenedor | ADR-011 |
| REQ-017 | API Gateway | api_gw | Contenedor | - |
| REQ-018 | 3+ servicios principales | microservicios | Contenedor | ADR-003 |
| REQ-019 | Alta disponibilidad | EKS Multi-AZ | Contenedor | ADR-022 |
| REQ-020 | Tolerancia a fallos | circuit_breaker | Componente | - |
| REQ-021 | DR | segunda región | - | ADR-023 |
| REQ-022 | Seguridad | todos | - | ADR-030 |
| REQ-023 | Monitoreo | CloudWatch, Grafana | - | ADR-024 |
| REQ-024 | Auto-healing | EKS | Contenedor | ADR-019 |
| REQ-025 | Excelencia operativa | DevSecOps | - | ADR-020 |
| REQ-026 | Normativa | todos | - | - |
| REQ-027 | Cloud baja latencia | AWS sa-east-1 | - | ADR-001 |
| REQ-028 | Desacoplamiento | microservicios, eventos | - | ADR-003 |
| REQ-029 | Justificación decisiones | ADRs | - | ADR-001 a ADR-030 |
| REQ-030 | Diagramas C4 | diagrams/ | - | - |

## Trazabilidad por dominio

Acá agrupamos todo por dominio, así podés ver de un vistazo qué requerimientos, componentes y ADRs corresponden a cada área del sistema.

| Dominio | Requerimientos | Componentes | ADRs |
|---|---|---|---|
| Identidad y Acceso | REQ-011, REQ-013 | svc_idp, svc_sesiones | ADR-008, ADR-009 |
| Clientes | REQ-006 | svc_perfil, svc_adaptador | ADR-002 |
| Productos y Cuentas | REQ-005 | svc_cuentas, svc_saldos | ADR-012 |
| Movimientos | REQ-001 | svc_movimientos, svc_estados | ADR-012 |
| Beneficiarios | - | svc_benef | - |
| Transferencias | REQ-002, REQ-003 | svc_orquestador, saga, outbox | ADR-015, ADR-016, ADR-017 |
| Pagos | REQ-004 | svc_pagos | - |
| Onboarding | REQ-012 | svc_kyc, svc_facial | ADR-026 |
| Antifraude | - | svc_antifraude | ADR-027 |
| Notificaciones | REQ-007, REQ-008 | notif_publisher | ADR-025 |
| Auditoría | REQ-014, REQ-015 | svc_audit | ADR-018, ADR-030 |
| Documentos | - | doc_generator | - |
| BFF | REQ-009, REQ-010 | bff_web, bff_mobile | ADR-005 |
