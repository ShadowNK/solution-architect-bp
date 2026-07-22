# Estimación de Costos

## Metodología

Acá hacemos una estimación **cualitativa** por rubros, tomando como base los servicios de AWS que seleccionamos y el volumen esperado del MVP: 1,000 usuarios, unos 100 concurrentes y entre 3 y 5 TPS.

## Escenarios

| Escenario | Usuarios | Concurrencia | TPS | Período |
|---|---|---|---|---|
| MVP | 1,000 | 100 | 3-5 | Meses 1-6 |
| Crecimiento medio | 5,000 | 500 | 15-25 | Meses 7-18 |
| Alta demanda | 20,000+ | 2,000 | 50-100 | Meses 19+ |

## Costos mensuales estimados por rubro (MVP)

| Rubro | Servicio | Costo estimado/mes | Notas |
|---|---|---|---|
| **Cómputo** | | | |
| EKS cluster | Amazon EKS | $73 | Costo fijo del clúster |
| Nodos (3x m5.large) | EC2 | $300 | 3 nodos Multi-AZ |
| **Balanceadores** | | | |
| ALB | ALB | $25 | Un ALB + reglas |
| **Base de datos** | | | |
| Aurora PostgreSQL | Aurora | $250 | db.r5.large, Multi-AZ |
| Backups | Aurora | $30 | Snapshots diarios |
| **Caché** | | | |
| ElastiCache Redis | Redis | $100 | cache.t3.medium, réplica |
| **Mensajería** | | | |
| SQS | SQS | $5 | ~1M mensajes/mes |
| SNS | SNS | $2 | ~100K publicaciones |
| EventBridge | EventBridge | $5 | ~500K eventos |
| **Almacenamiento** | | | |
| S3 | S3 | $10 | Documentos, comprobantes |
| **Red** | | | |
| Data transfer | Data Transfer | $50 | Salida de datos |
| **Observabilidad** | | | |
| CloudWatch | CloudWatch | $50 | Logs, métricas, alarmas |
| **Seguridad** | | | |
| KMS | KMS | $10 | Claves de cifrado |
| Secrets Manager | Secrets | $5 | ~10 secretos |
| WAF | WAF | $20 | Reglas OWASP |
| **Notificaciones** | | | |
| SES | SES | $10 | ~10K emails |
| FCM | FCM | $0 | Gratuito |
| **BIOMÉTRICA** | | | |
| Proveedor biométrico | Externo | $200 | ~1K verificaciones |
| **Conectividad** | | | |
| Direct Connect | DX | $300 | Conectividad híbrida |
| **Licencias** | | | |
| Herramientas varias | Licencias | $100 | Monitoreo, CI/CD |

### Total estimado MVP

| Categoría | Costo/mes |
|---|---|
| Cómputo + Red | $748 |
| Base de datos + Caché | $380 |
| Mensajería + Almacenamiento | $72 |
| Observabilidad + Seguridad | $95 |
| Externos (biometría, DX) | $500 |
| Licencias | $100 |
| **Total** | **~$1,895/mes** |

## Escenarios de crecimiento

| Rubro | MVP | Crecimiento medio | Alta demanda |
|---|---|---|---|
| EKS + EC2 | $373 | $900 | $3,000 |
| Aurora | $280 | $600 | $2,000 |
| Redis | $100 | $250 | $800 |
| SQS/SNS/EB | $12 | $50 | $200 |
| Observabilidad | $50 | $200 | $500 |
| Externos | $500 | $1,500 | $5,000 |
| **Total** | **~$1,895** | **~$4,500** | **~$15,000** |

## FinOps

| Práctica | Implementación |
|---|---|
| Tags | Cada recurso etiquetado con servicio, ambiente, owner |
| Cost allocation | AWS Cost Explorer por tags |
| Autoscaling | HPA para pods, Auto Scaling para EC2 |
| Lifecycle policies | S3, EBS, snapshots |
| Costo por usuario | Cálculo mensual de costo / usuarios activos |
| Costo por transacción | Cálculo de costo / transacciones completadas |
| Revisión mensual | Análisis de costos y optimización |
| Reserved Instances | Evaluar RI para Aurora y EC2 en MVP estable |

## Consideraciones

Acá van algunas consideraciones importantes para tener en cuenta:

1. **No proponemos comprometernos a un consumo alto desde el inicio.** Preferimos escalar de a poco, a medida que crece la base de usuarios.
2. **Direct Connect es el rubro fijo más pesado** del presupuesto. Ya vamos a evaluar si con una VPN Site-to-Site alcanza para el MVP.
3. **Los proveedores externos** — como el de biometría y validación documental — tienen costos que varían según el uso real, así que hay que tenerlo en cuenta.
4. **Los costos de desarrollo no están incluidos** acá; estamos hablando solo de infraestructura.
