# Arquitectura de Banca por Internet — BP

## Descripción

Diseño de arquitectura de solución para un sistema de banca por internet de la entidad **BP**. El sistema permite a los usuarios acceder al histórico de movimientos, realizar transferencias y pagos entre cuentas propias e interbancarias.

## Entregables

| Entregable | Descripción |
|---|---|
| `docs/arquitectura-bp.md` | Documento técnico completo |
| `diagrams/01-c4-contexto.png` | Diagrama C4 de Contexto |
| `diagrams/02-c4-contenedores.png` | Diagrama C4 de Contenedores |
| `diagrams/03-c4-componentes.png` | Diagrama C4 de Componentes |
| `diagrams/*.drawio` | Fuentes editables en Draw.io |

## Estructura del proyecto

```
├── README.md
├── problema.md                          # Enunciado del ejercicio
├── plan_maestro_arquitectura_banca_bp_mvp.md  # Plan de trabajo
├── docs/
│   ├── arquitectura-bp.md               # Documento principal
│   ├── secciones/                       # Contenido modular
│   └── imagenes/                        # Imágenes de apoyo
├── diagrams/
│   ├── 01-c4-contexto.drawio
│   ├── 01-c4-contexto.png
│   ├── 02-c4-contenedores.drawio
│   ├── 02-c4-contenedores.png
│   ├── 03-c4-componentes.drawio
│   └── 03-c4-componentes.png
```

## Stack tecnológico

- **Frontend Web**: React + TypeScript + Microfrontends
- **Frontend Móvil**: Flutter (iOS/Android)
- **Backend**: Microservicios en Kubernetes (AWS EKS)
- **Base de datos**: Amazon Aurora PostgreSQL
- **Caché**: Amazon ElastiCache (Redis)
- **Mensajería**: Amazon SQS + SNS/EventBridge
- **Autenticación**: OAuth 2.0 / OpenID Connect + PKCE
- **Cloud**: AWS (sa-east-1)

## Modelo C4

Los diagramas siguen el modelo C4 de Simon Brown:

1. **Contexto**: Vista de alto nivel para audiencias no técnicas
2. **Contenedores**: Aplicaciones, bases de datos y componentes técnicos
3. **Componentes**: Detalle interno de los microservicios (enfoque en Transferencias)

## Criterios de calificación cubiertos

- [x] Solución completa con justificación
- [x] Diagramas C4 de calidad
- [x] Segmentación de responsabilidades
- [x] Patrones arquitectónicos
- [x] Integración con servicios externos
- [x] Arquitectura frontend y móvil
- [x] Acceso a datos
- [x] Cloud (AWS)
- [x] Autenticación
- [x] Onboarding con biometría
- [x] Auditoría
- [x] Regulaciones bancarias
- [x] HA y tolerancia a fallos
- [x] Monitoreo

## Autor

Esteban Nicolas Inchiglema Romero

## Versión

2.0 — MVP
# solution-architect-bp
