# Alta Disponibilidad y Recuperación ante Desastres

## Objetivos

Acá definimos los números que guían todo el diseño de disponibilidad y recuperación. Son los objetivos que le damos al sistema para saber qué tan resiliente tiene que ser.

| Métrica | Objetivo | Justificación |
|---|---|---|
| SLA | 99.95% | Estándar bancario para servicios digitales |
| RTO | 1 hora | Tiempo máximo de inactividad aceptable |
| RPO | 5 minutos o menor | Pérdida máxima de datos propios |
| RPO Core | Cercano a cero | Operaciones registradas en Core no se pierden |

> Los objetivos se presentan como propuesta, pues el enunciado no fija valores.

## Alta Disponibilidad (HA)

### Multi-AZ

| Componente | Configuración Multi-AZ |
|---|---|
| EKS | Nodos en mínimo 2 AZ |
| Aurora PostgreSQL | Réplica sincrónica automática |
| ElastiCache Redis | Réplica con failover automático |
| ALB | Distribución entre AZ |
| SQS | Servicio gestionado, multi-AZ nativo |

### Redundancia de servicios críticos

| Servicio | Réplicas mínimas | Auto-scaling |
|---|---|---|
| API Gateway | Gestionado, multi-AZ | Automático |
| BFFs | 2 por canal | HPA (Horizontal Pod Autoscaler) |
| Microservicios críticos | 2+ por servicio | HPA |
| Base de datos | 1 primaria + 1 réplica | Storage elástico |
| Redis | 1 primaria + 1 réplica | Manual |

### Patrones de resiliencia

| Patrón | Implementación | Descripción |
|---|---|---|
| Circuit Breaker | Resilience4j / Hystrix | Bloquea llamadas cuando el servicio destino falla |
| Bulkhead | Semáforos por recurso | Aísla fallos por componente |
| Timeouts | Configurados por adaptador | Evita conexiones colgadas |
| Graceful degradation | Respuestas parciales | Funcionalidad reducida pero disponible |
| Retry with backoff | Exponencial + jitter | Reintentos inteligentes |
| Anti-affinity | PodAntiAffinity en K8s | Pods críticos en diferentes nodos |
| PDB | PodDisruptionBudget | Mínimo de pods disponibles durante mantenimiento |

### Degradación ante fallo del Core

| Componente | Comportamiento |
|---|---|
| Saldos | Nunca cacheado como actual; mensaje de "no disponible" |
| Datos básicos | Caché con marca de antigüedad |
| Movimientos | Caché con marca de antigüedad |
| Transferencias | Bloqueadas o pendientes solo con garantías |
| Pagos | Bloqueados con mensaje claro |

**Regla:** Sin reintentos agresivos contra el Core. Circuit breaker con umbral bajo.

## Recuperación ante Desastres (DR)

### Estrategia: Warm Standby / Pilot Light

| Elemento | Región primaria (sa-east-1) | Región DR |
|---|---|---|
| EKS | Activo | Configurado, escala reducida |
| Aurora | Primaria | Réplica cross-region |
| Redis | Activo | Reconstrucción automática |
| SQS/SNS | Activo | Servicio gestionado |
| S3 | Activo | Cross-region replication |
| DNS | Activo | Route 53 failover |

### Backups

| Tipo | Frecuencia | Retención | Cifrado |
|---|---|---|---|
| Aurora snapshots | Diario | 30 días | KMS |
| Aurora continuous | En tiempo real | 7 días | KMS |
| S3 versioning | Continuo | Lifecycle policy | SSE-S3 |
| EKS config | En cada deploy | Git history | N/A |
| Secrets | Rotación automática | Versión actual | KMS |

### Copia entre regiones

- Aurora: Réplica cross-region con < 1 minuto de lag
- S3: Cross-region replication configurada
- Imágenes ECR: Replicación automática

### Infrastructure as Code

- **Toda la infraestructura** está definida en Terraform
- Ambientes replicables con un comando
- Versionado en Git
- State management con S3 + DynamoDB

### Runbooks

| Escenario | Runbook | Tiempo estimado |
|---|---|---|
| Fallo de AZ | Failover automático | < 5 minutos |
| Fallo de región | Activación DR | < 1 hora |
| Corrupción de datos | Restauración desde backup | < 30 minutos |
| Ataque DDoS | WAF + CloudFront | Automático |
| Fallo del Core | Degradación elegante | Inmediato |

### Pruebas periódicas

| Prueba | Frecuencia | Responsable |
|---|---|---|
| Failover de AZ | Mensual | Equipo de operaciones |
| Restauración de backup | Trimestral | DBA |
| Simulacro DR | Semestral | Arquitecto + operaciones |
| Chaos engineering | Mensual | Equipo de plataforma |

## DNS Failover

```
www.bp-banca.com → Route 53 (Primary: sa-east-1) 
                  → Health check
                  → Si falla → Route 53 (DR: segunda región)
```
