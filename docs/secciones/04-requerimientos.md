# Requerimientos

## Matriz de trazabilidad

Esta es la matriz que relaciona cada requerimiento con su dominio, componente responsable y criterio de aceptación. Para armarla, mapeamos todo lo que el sistema tiene que hacer y lo cruzamos con la arquitectura que diseñamos.

| ID | Requerimiento | Tipo | Prioridad | Dominio | Componente responsable | Criterio de aceptación |
|---|---|---|---|---|---|---|
| REQ-001 | Acceso al histórico de movimientos | FN | Alta | Movimientos | svc_movimientos | Retorna movimientos paginados en < 4s |
| REQ-002 | Transferencias entre cuentas propias | FN | Alta | Transferencias | svc_orquestador | Débito y crédito registrado, idempotente |
| REQ-003 | Transferencias interbancarias | FN | Alta | Transferencias | interbank_adapter | Confirmación en < 10s (aceptación) |
| REQ-004 | Pagos de servicios básicos | FN | Media | Pagos | svc_pagos | Pago registrado y comprobante generado |
| REQ-005 | Datos desde Core bancario | FN | Alta | Productos | svc_cuentas | Integración REST con ACL |
| REQ-006 | Datos desde sistema complementario | FN | Media | Clientes | svc_adaptador | Normalización de datos |
| REQ-007 | Notificación por correo | FN | Alta | Notificaciones | notif_publisher | Email enviado en < 2s post-evento |
| REQ-008 | Notificación push | FN | Alta | Notificaciones | notif_publisher | Push enviado en < 2s post-evento |
| REQ-009 | SPA web | FN | Alta | Frontend | SPA React | Acceso vía navegador moderno |
| REQ-010 | App móvil multiplataforma | FN | Alta | Frontend | Flutter | iOS y Android desde código único |
| REQ-011 | Autenticación OAuth 2.0 | FN | Alta | Identidad | svc_idp | Login exitoso con PKCE |
| REQ-012 | Onboarding con reconocimiento facial | FN | Alta | Onboarding | svc_facial | KYC completado con liveness |
| REQ-013 | Biometría post-onboarding | FN | Media | Identidad | svc_sesiones | Login con huella/rostro |
| REQ-014 | Auditoría de acciones | FN | Alta | Auditoría | svc_audit | Toda acción registrada append-only |
| REQ-015 | Base de datos de auditoría | FNN | Alta | Auditoría | db_audit | WORM, sin update/delete desde app |
| REQ-016 | Persistencia para clientes frecuentes | FNN | Media | Productos | cache_adapter | Redis con TTL y invalidación |
| REQ-017 | API Gateway como capa de integración | FNN | Alta | Infra | api_gw | Rate limiting, auth, routing |
| REQ-018 | 3 servicios principales (mínimo) | FN | Alta | Backend | microservicios | Datos básicos, movimientos, transferencias |
| REQ-019 | Alta disponibilidad | FNN | Alta | Infra | EKS Multi-AZ | SLA 99.95% |
| REQ-020 | Tolerancia a fallos | FNN | Alta | Backend | circuit_breaker | Degradación elegante |
| REQ-021 | Recuperación ante desastres | FNN | Alta | Infra | DR | RTO 1h, RPO 5min |
| REQ-022 | Seguridad | FNN | Alta | Transversal | todos | Zero Trust, mTLS, KMS |
| REQ-023 | Monitoreo | FNN | Alta | Operación | observabilidad | CloudWatch + Grafana + SIEM |
| REQ-024 | Auto-healing | FNN | Media | Infra | EKS | Reinicio y rescheduling automático |
| REQ-025 | Excelencia operativa | FNN | Media | Operación | DevSecOps | CI/CD, GitOps, runbooks |
| REQ-026 | Elementos normativos | FNN | Alta | Cumplimiento | todos | LOPDP, ISO 27001, OWASP |
| REQ-027 | Cloud con baja latencia | FNN | Alta | Infra | AWS | sa-east-1, Direct Connect |
| REQ-028 | Arquitectura desacoplada | FNN | Alta | Diseño | todos | Microservicios, eventos |
| REQ-029 | Justificación de decisiones | FNN | Alta | Documento | todos | Mínimo 2 fundamentos por decisión |
| REQ-030 | Diagramas C4 | FNN | Alta | Documento | todos | Contexto, Contenedores, Componentes |

## Leyenda de tipos

- **FN**: Funcional
- **FNN**: No funcional

## Leyenda de prioridad

- **Alta**: Obligatorio para el MVP
- **Media**: Importante pero con alternativa de degradación
- **Baja**: Nice-to-have
