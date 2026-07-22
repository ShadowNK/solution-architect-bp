# Resumen Ejecutivo

## Contexto

La idea es bastante clara: BP necesita un sistema de banca por internet donde sus clientes puedan hacer consultas, transferencias y pagos de forma segura y confiable. No es algo trivial, porque la solución tiene que integrarse con los sistemas que ya tienen (el Core bancario y el sistema complementario de cliente), y además hay que cumplir con todas las normativas financieras que aplican.

## Solución propuesta

La arquitectura que diseñamos es de microservicios, desplegada en **Amazon EKS** (que es Kubernetes administrado por AWS). La idea es la siguiente:

- **Frontend web** en React usando microfrontends y un BFF dedicado
- **Frontend móvil** en Flutter, con capacidades nativas de biometría
- **Backend** compuesto por 13 dominios pensados con DDD, que se comunican mediante API Gateway y BFFs
- **Mensajería asíncrona** usando Amazon SQS y EventBridge para auditoría, notificaciones y documentos
- **Persistencia** en Aurora PostgreSQL Multi-AZ, con esquemas separados por dominio
- **Caché** en ElastiCache Redis para optimizar las lecturas
- **Autenticación** con OAuth 2.0 / OpenID Connect y PKCE
- **Onboarding** con reconocimiento facial y liveness detection

## Decisiones clave

| Decisión | Opción principal | Alternativa descartada | Razón |
|---|---|---|---|
| Arquitectura | Microservicios | Monolito modular | Escalabilidad independiente, desacoplamiento |
| Cloud | AWS sa-east-1 | Azure | Madurez de servicios gestionados, costo |
| Móvil | Flutter | React Native | Rendimiento nativo, ecosistema biometría |
| Frontend | React + MFE | Angular | Comunidad, ecosistema, BFF patterns |
| Mensajería | SQS/SNS | Kafka | Costo para 3 TPS, operación administrada |
| Base de datos | Aurora PostgreSQL | RDS vanilla | Performance, HA nativa, escalabilidad |
| Caché | Redis (ElastiCache) | Memcached | Estructuras de datos, persistencia, pub/sub |
| Patrón transferencias | Saga orquestada | Coreografía | Control centralizado, trazabilidad financiera |

## Criterios de calificación cubiertos

Para que tengas una idea de todo lo que cubre este documento, acá van los criterios que se atacaron:

- Solución completa con justificación teórica (mínimo 2 por decisión)
- Diagramas C4 de Contexto, Contenedores y Componentes
- Segmentación de responsabilidades por dominio
- Patrones: Saga, Outbox/Inbox, Circuit Breaker, Repository, ACL
- Integración con Core, interbancario, biométrico, notificaciones
- Arquitectura frontend (React + MFE) y móvil (Flutter)
- Acceso a datos con PostgreSQL y Redis
- Cloud AWS con servicios gestionados
- Autenticación OAuth 2.0 + PKCE + MFA
- Onboarding con KYC y reconocimiento facial
- Auditoría append-only, WORM, SIEM
- HA Multi-AZ, DR segunda región, auto-healing EKS
- Monitoreo CloudWatch + Grafana + SIEM
- Normativa: LOPDP, ISO 27001, OWASP, AML/KYC

## Entregables

1. Tres diagramas C4 (Contexto, Contenedores, Componentes)
2. Documento técnico con 30 secciones
3. Resúmenes de 30 ADRs
4. Matriz de trazabilidad completa
5. Estimación de costos por escenarios
6. Repositorio GitHub público
