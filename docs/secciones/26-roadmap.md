# Roadmap Evolutivo

## Visión

El MVP es apenas el punto de partida. La idea es que la arquitectura esté preparada para ir incorporando nuevos dominios, APIs y eventos a medida que la plataforma bancaria digital crezca y se complete.

## Fase 1: MVP (Meses 1-6)

| Capacidad | Estado |
|---|---|
| Autenticación OAuth 2.0 | Incluido |
| Onboarding con KYC | Incluido |
| Consulta de movimientos | Incluido |
| Transferencias propias, mismo banco, interbancarias | Incluido |
| Pagos de servicios básicos | Incluido |
| Notificaciones dual (correo + push) | Incluido |
| Auditoría integral | Incluido |
| Antifraude básico | Incluido |

## Fase 2: Expansión (Meses 7-12)

| Capacidad | Dominio | Dependencias |
|---|---|---|
| Transferencias recurrentes/programadas | Transferencias | Orquestación temporal, calendario |
| Estados de cuenta descargables | Documentos | PDF generation, S3 |
| Gestión avanzada de beneficiarios | Beneficiarios | Límites, validaciones adicionales |
| Push approval (step-up) | Identidad | Integración con IdP |
| Passkeys (FIDO2) | Identidad | Soporte IdP |
| Dashboard de costos | FinOps | Cost allocation tags |

## Fase 3: Madurez (Meses 13-18)

| Capacidad | Dominio | Dependencias |
|---|---|---|
| Pagos QR | Pagos | Infraestructura física, proveedores |
| Transferencias internacionales | Transferencias | Compliance, divisas, regulación |
| Banca empresarial | Nuevo dominio | Multi-usuario, aprobaciones, RBAC avanzado |
| Doble aprobación | Transferencias | Workflow de aprobación |
| Créditos | Nuevo dominio | Scoring, regulación bancaria |
| Inversiones | Nuevo dominio | Mercados, regulación |

## Fase 4: Plataforma (Meses 19+)

| Capacidad | Dominio | Dependencias |
|---|---|---|
| Marketplace de servicios | Nuevo dominio | APIs abiertas, third-party |
| Banca como servicio (BaaS) | Plataforma | APIs externas, SDKs |
| IA/ML para antifraude | Riesgo | Modelos de ML, datos históricos |
| Chatbot / asistente virtual | Nuevo dominio | NLP, integración con soporte |
| Open Banking | Plataforma | APIs abiertas, regulación |

## Evolución arquitectónica

| Componente | MVP | Futuro |
|---|---|---|
| Base de datos | Un clúster, esquemas por dominio | Separación física para dominios críticos |
| Redis | Primaria-réplica | Clúster Multi-AZ |
| Mensajería | SQS/SNS | Evaluar Kafka para streaming |
| Service mesh | No (mTLS manual si aplica) | Istio o AWS App Mesh |
| Monitoreo | CloudWatch + Grafana | APM completo (Datadog o similar) |
| ML | No | SageMaker para antifraude |
| API Gateway | Existente | Evaluar migración a API Gateway v2 |

## Criterios de incorporación

Una nueva capacidad se incorpora al roadmap cuando se dan todas estas condiciones:

1. Es requerimiento del negocio
2. La arquitectura lo soporta sin cambio mayor
3. El costo es justificable
4. Cumple con regulaciones aplicables
5. No compromete la estabilidad del MVP
