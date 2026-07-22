# Decisiones Arquitectónicas (ADRs)

## Resumen de ADRs

Acá vas a encontrar todas las decisiones arquitectónicas que tomamos para el proyecto. Cada una incluye: contexto, decisión, al menos dos fundamentos, alternativas que evaluamos, ventajas, desventajas, riesgos, mitigaciones e impacto. Son 30 ADRs que cubren desde la elección del cloud provider hasta el patrón de auditoría.

---

### ADR-001: Cloud Provider — AWS

**Contexto:** Necesitábamos elegir un cloud provider para toda la infraestructura del proyecto.  
**Decisión:** AWS (región sa-east-1).  
**Fundamentos:**
1. Madurez de servicios gestionados (EKS, Aurora, ElastiCache, SQS)
2. Costo competitivo para el volumen del MVP  

**Alternativa:** Azure. La evaluamos pero la descartamos porque la integración nativa con los servicios que ya habíamos seleccionado no era tan buena.  
**Riesgo:** Vendor lock-in. **Mitigación:** Usamos Terraform, estándares abiertos y abstracciones para no quedar atados a AWS.

---

### ADR-002: Arquitectura híbrida

**Contexto:** El Core bancario vive on-premise y no hay posibilidad de migrarlo.  
**Decisión:** Arquitectura híbrida con conectividad Direct Connect / VPN.  
**Fundamentos:**
1. El Core es un sistema legado estable que no debe modificarse
2. La nube ofrece escalabilidad y servicios gestionados  

**Alternativa:** Migración completa del Core. No era viable ni por costo ni por riesgo.

---

### ADR-003: Microservicios

**Contexto:** El sistema necesitaba desacoplamiento y escalabilidad.  
**Decisión:** Arquitectura basada en microservicios.  
**Fundamentos:**
1. Escalabilidad independiente por dominio
2. Aislamiento de fallos y despliegues  

**Alternativa:** Monolito modular. Es más simple pero no nos daba la escalabilidad que necesitábamos.

---

### ADR-004: Domain-Driven Design (DDD)

**Contexto:** Necesitábamos una estrategia clara de descomposición del dominio.  
**Decisión:** DDD con referencia a BIAN.  
**Fundamentos:**
1. Alinea código, datos y responsabilidades
2. BIAN proporciona una taxonomía bancaria probada  

---

### ADR-005: Backend for Frontend (BFF)

**Contexto:** Web y móvil tienen necesidades bastante diferentes entre sí.  
**Decisión:** BFF separados por canal.  
**Fundamentos:**
1. Adaptan las respuestas según el canal
2. Reducen el acoplamiento y la exposición innecesaria  

---

### ADR-006: React + Microfrontends (Web)

**Contexto:** Necesitábamos una SPA para el canal web.  
**Decisión:** React con microfrontends.  
**Fundamentos:**
1. Independencia de dominios y equipos
2. Ecosistema maduro y comunidad amplia  

**Alternativa:** Angular. Lo evaluamos pero descartamos porque la flexibilidad para MFE era menor.

---

### ADR-007: Flutter (Móvil)

**Contexto:** Necesitábamos una app multiplataforma.  
**Decisión:** Flutter.  
**Fundamentos:**
1. Base común para iOS/Android con rendimiento nativo
2. Ecosistema maduro de biometría y almacenamiento seguro  

**Alternativa:** React Native. La evaluamos pero Flutter nos ofrece mejor control visual y rendimiento.

---

### ADR-008: OAuth 2.0 / OIDC + PKCE

**Contexto:** Necesitábamos un estándar de autenticación robusto.  
**Decisión:** Authorization Code Flow + PKCE.  
**Fundamentos:**
1. Seguro para SPA y móvil (no expone tokens)
2. Recomendado por OAuth 2.0 Security BCP  

**Alternativa:** Implicit Flow. Está deprecated y es menos seguro.

---

### ADR-009: Tokens opacos

**Contexto:** Teníamos que decidir el formato de los tokens.  
**Decisión:** Tokens opacos con introspection.  
**Fundamentos:**
1. No expone información sensible en el token
2. Permite revocación inmediata  

---

### ADR-010: SQS/SNS sobre Kafka

**Contexto:** Necesitábamos mensajería asíncrona.  
**Decisión:** Amazon SQS + SNS/EventBridge.  
**Fundamentos:**
1. Menor costo y operación para 3 TPS
2. DLQ, reintentos y escalabilidad administrados por AWS  

**Alternativa:** Kafka. Lo dejamos reservado para streaming futuro de alto volumen.

---

### ADR-011: Redis (ElastiCache)

**Contexto:** Necesitábamos una caché distribuida.  
**Decisión:** ElastiCache Redis Multi-AZ.  
**Fundamentos:**
1. Estructuras de datos ricas (strings, hashes, lists, sets)
2. Persistencia y replicación nativas  

**Alternativa:** Memcached. Tiene menos funcionalidades y no nos cerraba.

---

### ADR-012: Cache-aside

**Contexto:** Necesitábamos definir la estrategia de caché.  
**Decisión:** Cache-aside con invalidación por eventos.  
**Fundamentos:**
1. Solo se cachea lo que se solicita (lazy loading)
2. Si Redis falla, tenemos un fallback natural al Core  

---

### ADR-013: Aurora PostgreSQL

**Contexto:** Necesitábamos una base de datos relacional robusta.  
**Decisión:** Amazon Aurora PostgreSQL Multi-AZ.  
**Fundamentos:**
1. Rendimiento superior a PostgreSQL estándar
2. Alta disponibilidad nativa con failover automático  

---

### ADR-014: Ownership por esquema

**Contexto:** Múltiples servicios comparten un mismo clúster de base de datos.  
**Decisión:** Esquemas separados por dominio, con credenciales dedicadas.  
**Fundamentos:**
1. Equilibrio entre costo y separación
2. Ningún servicio lee tablas de otro dominio  

---

### ADR-015: Saga orquestada

**Contexto:** Las transferencias requieren coordinación multi-paso.  
**Decisión:** Saga orquestada.  
**Fundamentos:**
1. Centraliza el estado y la trazabilidad
2. Es más controlable que coreografía para el dominio financiero  

---

### ADR-016: Outbox/Inbox

**Contexto:** Necesitábamos consistencia entre el dominio y la mensajería.  
**Decisión:** Transactional Outbox + Inbox Pattern.  
**Fundamentos:**
1. Garantiza la publicación de eventos
2. Deduplicación en los consumidores  

---

### ADR-017: Idempotencia multicapa

**Contexto:** Las transferencias deben ser idempotentes.  
**Decisión:** Idempotencia en 8 capas.  
**Fundamentos:**
1. Protección contra duplicados en cada capa del sistema
2. Garantía end-to-end de no duplicación  

---

### ADR-018: Auditoría append-only

**Contexto:** La regulación exige un registro inmutable de auditoría.  
**Decisión:** Append-only + WORM.  
**Fundamentos:**
1. Cumplimiento normativo
2. Integridad de los registros  

---

### ADR-019: EKS

**Contexto:** Necesitábamos orquestación de contenedores.  
**Decisión:** Amazon EKS.  
**Fundamentos:**
1. Kubernetes administrado, menor carga operativa para el equipo
2. Multi-AZ nativo, auto-healing  

---

### ADR-020: Terraform + Argo CD

**Contexto:** Necesitábamos Infrastructure as Code y GitOps.  
**Decisión:** Terraform para infraestructura, Argo CD para despliegues.  
**Fundamentos:**
1. Terraform es estándar multi-cloud
2. Argo CD ofrece despliegue declarativo y rollback sencillo  

---

### ADR-021: Canary deployments

**Contexto:** Necesitábamos un mecanismo de despliegue seguro.  
**Decisión:** Canary con monitoreo automático.  
**Fundamentos:**
1. Reduce el riesgo de despliegues a producción
2. Rollback automático si las métricas no están bien  

---

### ADR-022: Multi-AZ

**Contexto:** Necesitábamos alta disponibilidad real.  
**Decisión:** Multi-AZ para todos los servicios críticos.  
**Fundamentos:**
1. Tolerancia a fallo de zona de disponibilidad
2. Failover automático  

---

### ADR-023: DR warm standby

**Contexto:** Necesitábamos un plan de recuperación ante desastres.  
**Decisión:** Warm standby en segunda región.  
**Fundamentos:**
1. RTO de 1 hora es factible
2. Costo razonable comparado con cold standby  

---

### ADR-024: CloudWatch + Grafana

**Contexto:** Necesitábamos observabilidad completa del sistema.  
**Decisión:** CloudWatch (logs, métricas) + Grafana (dashboards).  
**Fundamentos:**
1. CloudWatch es nativo de AWS y se integra directo
2. Grafana para visualización avanzada y dashboards personalizados  

---

### ADR-025: SES + FCM

**Contexto:** Necesitábamos 2 canales de notificación.  
**Decisión:** Amazon SES (correo) + Firebase Cloud Messaging (push).  
**Fundamentos:**
1. SES: costo bajo, soporta alto volumen
2. FCM: gratuito y multiplataforma  

---

### ADR-026: Biometría externa

**Contexto:** El onboarding requiere reconocimiento facial.  
**Decisión:** Proveedor externo (AWS Rekognition o Azure Face API).  
**Fundamentos:**
1. Liveness detection ya maduro y probado
2. No tiene sentido construir infraestructura biométrica propia  

---

### ADR-027: Antifraude con scoring

**Contexto:** Necesitábamos un sistema de detección de fraude.  
**Decisión:** Motor de reglas + scoring.  
**Fundamentos:**
1. Evaluación en tiempo real
2. Decisiones auditables y trazables  

---

### ADR-028: REST + Eventos

**Contexto:** Necesitábamos definir la estrategia de comunicación entre servicios.  
**Decisión:** REST síncrono para consultas, eventos asíncronos para procesos secundarios.  
**Fundamentos:**
1. REST: simple, ampliamente soportado
2. Eventos: desacoplamiento para auditoría y notificaciones  

---

### ADR-029: OpenAPI/AsyncAPI

**Contexto:** Necesitábamos definir contratos de API claros.  
**Decisión:** OpenAPI para REST, AsyncAPI para eventos.  
**Fundamentos:**
1. Son estándares ampliamente adoptados
2. Permiten generación de código y mocks  

---

### ADR-030: WORM para auditoría

**Contexto:** Los registros de auditoría deben ser inmutables.  
**Decisión:** WORM (Write Once Read Many).  
**Fundamentos:**
1. Cumplimiento de retención regulatoria
2. Integridad de la evidencia  

---

## Plantilla ADR

Si necesitás crear un ADR nuevo, esta es la plantilla que usamos:

```markdown
# ADR-NNN: [Título]

**Fecha:** YYYY-MM-DD
**Estado:** Aceptado / Propuesto / Obsoleto
**Decisor:** [Rol]

## Contexto
[Descripción del problema]

## Decisión
[Qué se decidió]

## Fundamentos
1. [Fundamento 1]
2. [Fundamento 2]

## Alternativas evaluadas
- [Alternativa 1]: [Por qué se descartó]
- [Alternativa 2]: [Por qué se descartó]

## Ventajas
- [Ventaja 1]
- [Ventaja 2]

## Desventajas
- [Desventaja 1]
- [Desventaja 2]

## Riesgos
- [Riesgo 1]: [Mitigación]

## Impacto
- [Impacto en la arquitectura]
```
