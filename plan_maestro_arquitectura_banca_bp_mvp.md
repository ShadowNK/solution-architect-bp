# Plan maestro de trabajo
## Arquitectura de banca por internet BP — MVP

**Objetivo:** Fuente de todo el conocimiento, terminologias y procesos que se reliza. Tambien tiene concideraciones y supuestos.
**Alcance:** planificación, decisiones preliminares, validaciones, diagramas y criterios de calidad  
**Entrega final posterior:** PDF y diagramas C4 editables en Draw.io

---

## 1. Propósito

Este documento organiza el trabajo necesario para diseñar la arquitectura de solución de un sistema de banca por internet para la entidad **BP**, asegurando que el resultado:

- responda al enunciado del problema;
- cubra los tres niveles obligatorios del modelo C4;
- incluya mínimo dos fundamentos por decisión arquitectónica relevante;
- contemple seguridad, alta disponibilidad, tolerancia a fallos, recuperación ante desastres, monitoreo, auto-healing y excelencia operativa;
- sea viable como MVP, pero escalable;
- mantenga trazabilidad entre requerimientos, decisiones, componentes y diagramas;
- pueda utilizarse como base del PDF final.

---

## 2. Entregables

### 2.1 Obligatorios

1. Diagrama C4 de Contexto.
2. Diagrama C4 de Contenedores.
3. Diagrama C4 de Componentes.
4. Explicación detallada de la arquitectura.
5. Justificación teórica de decisiones y alternativas evaluadas.
6. Consideraciones regulatorias y de protección de datos.
7. Diseño de alta disponibilidad, tolerancia a fallos y DR.
8. Seguridad y monitoreo.
9. Excelencia operativa y auto-healing.
10. Documento PDF organizado y legible.
11. Repositorio público de GitHub con el PDF.

### 2.2 Adicionales de valor

- matriz de requerimientos funcionales y no funcionales;
- ADR resumidos;
- matriz de trazabilidad;
- riesgos y mitigaciones;
- estimación de costos por escenarios;
- roadmap evolutivo;
- glosario y referencias;
- propuesta conceptual de implementación por fases.

---

## 3. Alcance funcional del MVP

### 3.1 Incluido

El MVP estará dirigido a **personas naturales** e incluirá:

- autenticación;
- onboarding móvil;
- consulta de datos básicos del cliente;
- consulta de productos y cuentas;
- consulta de saldo en tiempo real;
- consulta de movimientos;
- transferencias entre cuentas propias;
- transferencias entre cuentas del mismo banco;
- transferencias interbancarias;
- pago de servicios básicos;
- notificaciones por correo y push;
- descarga de estados de cuenta como funcionalidad adicional;
- generación de comprobantes;
- gestión de beneficiarios;
- auditoría integral;
- controles antifraude.

### 3.2 Fuera del MVP

- transferencias internacionales;
- transferencias recurrentes o programadas;
- pagos QR;
- tarjetas;
- inversiones;
- créditos;
- banca empresarial;
- doble aprobación;
- reclamos;
- desarrollo de software.

Estas capacidades quedarán en el roadmap y la arquitectura deberá permitir incorporarlas mediante nuevos dominios, APIs y eventos.

### 3.3 Roles

- Cliente bancario.
- Operador de soporte.
- Analista antifraude.
- Auditor.
- Administrador de plataforma.
- Responsable de seguridad.

Los depósitos y retiros no son roles. Podrán aparecer como movimientos provenientes del Core, pero no serán funciones digitales del MVP.

---

## 4. Volumen y rendimiento

- Usuarios registrados: **1.000**.
- Concurrencia estimada: **100 usuarios**.
- Consultas promedio: **5 por segundo**.
- Transferencias promedio: **3 por segundo**.
- Crecimiento anual: **20 % a 40 %**.
- Operación: nacional.

### 4.1 Objetivos de respuesta

| Operación | Objetivo máximo |
|---|---:|
| Inicio de sesión biométrico | 5 s |
| Consulta de saldo | 2 s |
| Consulta de movimientos | 4 s |
| Transferencia | 10 s para aceptación o resultado inicial |
| Notificación | 2 s desde el evento procesado |
| Flujo integral | 30 s |

Para transferencias interbancarias se distinguirá:

- **tiempo de aceptación**: recepción, validación y registro;
- **tiempo de liquidación**: confirmación final del sistema externo.

No se mantendrá una conexión HTTP abierta durante procesos prolongados. La transacción tendrá una máquina de estados.

---

## 5. Arquitectura objetivo

Se propondrá una arquitectura:

- basada en microservicios;
- orientada a dominios;
- event-driven para procesos asíncronos;
- API-first;
- cloud-native;
- híbrida por integración con Core on-premise;
- desplegada en Kubernetes administrado en AWS;
- integrada mediante API Gateway existente;
- con BFF separados para web y móvil;
- con consistencia local y consistencia eventual controlada entre dominios.

### 5.1 Justificación de microservicios

1. Permiten escalar de forma independiente los dominios con mayor demanda.
2. Aíslan fallos y ciclos de despliegue.

Alternativa: monolito modular. Sería más simple y económico, pero el ejercicio prioriza desacoplamiento, escalabilidad y segmentación de responsabilidades.

### 5.2 Justificación de eventos

1. Desacoplan transferencias de auditoría, notificaciones y documentos.
2. Permiten reintentos, DLQ y recuperación.

Alternativa: flujo totalmente síncrono, descartado para procesos secundarios por su mayor acoplamiento y propagación de fallos.

---

## 6. Dominios y microservicios

La descomposición se basará en DDD y se contrastará principalmente con **BIAN**. TM Forum se utilizará solo como referencia complementaria para API governance y componentes desacoplados; BIAN será la referencia primaria por su enfoque bancario.

### 6.1 Identidad y acceso

- IdP OAuth 2.0 / OpenID Connect.
- Sesiones y dispositivos.
- Autenticación reforzada.
- Gestión de factores y recuperación.

### 6.2 Clientes

- Perfil de cliente.
- Consolidación de información.
- Adaptador al sistema complementario.
- Consentimientos y preferencias.

### 6.3 Productos y cuentas

- Cuentas y productos.
- Saldos en tiempo real.
- Adaptador al Core.
- Catálogos.

### 6.4 Movimientos y estados de cuenta

- Movimientos.
- Estados de cuenta.
- Caché de movimientos recientes.
- Generación asíncrona de documentos.

### 6.5 Beneficiarios

- Alta y validación.
- Periodo de enfriamiento.
- Verificación antifraude.
- Límites.

### 6.6 Transferencias

- Orquestador.
- Máquina de estados.
- Idempotencia.
- Integración Core/interbancaria.
- Outbox.
- Conciliación básica.

### 6.7 Pagos

- Pagos de servicios básicos.
- Catálogo de proveedores.
- Adaptadores.
- Confirmación y comprobantes.

### 6.8 Onboarding y KYC

- Orquestador.
- Validación documental.
- Registro Civil.
- Reconocimiento facial y liveness.
- Consentimiento biométrico.
- AML y listas restrictivas.

### 6.9 Riesgo y antifraude

- Motor de reglas.
- Scoring.
- Device fingerprint.
- Límites y velocity checks.
- Cola de revisión.
- Consola autorizada.

### 6.10 Notificaciones

- Plantillas.
- Preferencias.
- Correo.
- Push.
- Reintentos y DLQ.

### 6.11 Auditoría

- Ingesta.
- Sanitización.
- Persistencia inmutable.
- Consulta autorizada.
- Integración SIEM.

### 6.12 Documentos

- Comprobantes.
- Estados de cuenta.
- Almacenamiento cifrado.
- URLs firmadas.

### 6.13 BFF

- Web BFF.
- Mobile BFF.

Justificación:

1. Adaptan respuestas por canal.
2. Reducen acoplamiento y exposición de servicios internos.

---

## 7. Integración

Se asumirá:

- Core con datos básicos, productos, saldos y movimientos;
- sistema complementario de cliente;
- API Gateway existente;
- proveedor de identidad configurable;
- Registro Civil;
- proveedores interbancarios;
- proveedores de servicios básicos;
- correo y push.

La capa de integración incorporará:

- API Gateway;
- BFF;
- Anti-Corruption Layer;
- adaptadores;
- normalización;
- timeouts;
- circuit breakers;
- retries limitados;
- bulkheads;
- trazabilidad;
- mapeo de errores;
- colas.

### 7.1 Anti-Corruption Layer

1. Protege el dominio frente a modelos legados.
2. Facilita sustituir o ampliar integraciones.

---

## 8. Caché

Redis será una optimización y **no** una fuente de verdad.

### 8.1 Usos

- caché distribuida;
- idempotencia temporal;
- rate limiting;
- locks de corta duración;
- coordinación transitoria;
- protección contra cache stampede.

### 8.2 Política preliminar

| Dato | Estrategia | TTL inicial |
|---|---|---:|
| Catálogos | Cache-aside | 30–60 min |
| Datos básicos poco variables | Cache-aside | 5–15 min |
| Productos | Cache-aside | 2–5 min |
| Movimientos recientes | Cache-aside + invalidación | Hasta 5 min |
| Saldos | Sin caché funcional | Tiempo real |
| Idempotencia | Registro temporal | 1–24 h |
| Lock | Coordinación breve | Segundos |

### 8.3 Estrategias

- cache-aside;
- invalidación por eventos;
- refresh-ahead para catálogos;
- jitter en TTL;
- single-flight;
- fallback al Core;
- circuit breaker para proteger el Core.

### 8.4 Seguridad

No se implementará cifrado manual por pares público/privado como sustituto de estándares. Se utilizará:

- TLS;
- cifrado en reposo con KMS;
- subredes privadas;
- autenticación del clúster;
- rotación;
- minimización;
- cifrado de campos cuando aplique;
- prohibición de tokens, contraseñas, OTP o biometría en caché.

### 8.5 Disponibilidad

Opción principal: ElastiCache Redis/Valkey Multi-AZ con réplica y failover. Para costo inicial se podrá usar una topología primaria-réplica y escalar después.

---

## 9. Mensajería

### 9.1 Selección preliminar

Se priorizará **Amazon SQS + SNS/EventBridge** sobre Kafka.

Razones:

1. Menor costo y operación para 3 TPS.
2. DLQ, reintentos, cifrado y escalabilidad administrados.
3. SQS FIFO permite ordenamiento por grupo y deduplicación auxiliar.
4. Kafka se reservará para streaming y replay de alto volumen.

### 9.2 Flujos asíncronos

- transferencias diferidas;
- notificaciones;
- documentos;
- auditoría;
- invalidación de caché;
- antifraude;
- conciliación.

### 9.3 Garantía

Se asumirá **at-least-once** con:

- idempotencia;
- Outbox;
- Inbox;
- restricciones únicas;
- consumidores idempotentes;
- DLQ;
- tres reintentos;
- exponential backoff con jitter.

---

## 10. Idempotencia y duplicados

### 10.1 Corrección obligatoria

Un OTP/TOTP de seis dígitos y 30 segundos **no** debe utilizarse como idempotency key. Sirve para autenticación, no para unicidad.

### 10.2 Diseño recomendado

- Cliente genera UUID/ULID seguro.
- Gateway exige `Idempotency-Key`.
- Servicio de transferencias es dueño de la validación.
- Se asocia con usuario, operación y payload normalizado.
- Misma clave y mismo payload: retorna resultado previo.
- Misma clave y payload distinto: rechaza.
- PostgreSQL aplica restricción única.

### 10.3 Capas

1. Idempotency key.
2. Registro persistente.
3. Restricción única.
4. Inbox Pattern.
5. Referencia única en Core.
6. Máquina de estados.
7. Lock Redis breve.
8. Deduplicación FIFO cuando aplique.

Redis no será la única garantía.

### 10.4 Duración

- Idempotencia: mínimo 1 hora; se evaluará 24 horas.
- Lock: segundos, no una hora.
- Timeout obligatorio.
- Recuperación por estados y conciliación.

### 10.5 Operación manual

No se permitirá repetir arbitrariamente una transferencia, pero sí una consola segura para:

- consultar estado;
- reintentar pasos idempotentes;
- liberar procesos no financieros;
- iniciar conciliación;
- escalar a revisión.

Toda acción tendrá RBAC, enmascaramiento y auditoría.

---

## 11. Transferencias

Se utilizará una **Saga orquestada**.

Justificación:

1. Centraliza estado y trazabilidad.
2. Facilita timeouts, reintentos y fallos parciales.
3. Es más controlable que una coreografía para operaciones financieras.

### 11.1 Flujo

1. Solicitud con idempotency key.
2. Validación del gateway.
3. Contexto del BFF.
4. Validación de idempotencia.
5. Creación en `RECEIVED`.
6. Validación de cuenta, beneficiario y límites.
7. Antifraude.
8. Step-up si aplica.
9. Registro transaccional.
10. Outbox.
11. Integración Core/external.
12. Respuesta.
13. Cambio de estado.
14. Invalidación de movimientos.
15. Comprobante.
16. Auditoría y notificación.

### 11.2 Estados

- RECEIVED
- VALIDATING
- AUTHENTICATION_REQUIRED
- AUTHORIZED
- PROCESSING
- PENDING_EXTERNAL
- PENDING_REVIEW
- COMPLETED
- REJECTED
- FAILED
- EXPIRED

---

## 12. Persistencia

### 12.1 PostgreSQL

Preferencia: Amazon Aurora PostgreSQL o RDS PostgreSQL Multi-AZ.

### 12.2 Separación lógica

Una sola base compartida sin ownership contradice la independencia de microservicios. Para equilibrar costo:

- un mismo clúster administrado;
- esquema y credenciales por dominio;
- ningún servicio lee tablas de otro;
- integración por API/eventos;
- separación física futura para dominios críticos.

### 12.3 Fuente de verdad

- Core: saldos, productos y transacciones bancarias.
- Nuevo sistema: estados de proceso, idempotencia, beneficiarios, consentimientos, dispositivos y preferencias.
- Movimientos: proyección/caché, no ledger alternativo.

### 12.4 Patrones

- Repository;
- Unit of Work local;
- Outbox;
- Inbox;
- optimistic locking;
- CQRS selectivo;
- read models;
- particionamiento por fecha donde aporte valor.

Las réplicas de lectura no se usarán para saldos o decisiones transaccionales fuertes.

---

## 13. Auditoría

### 13.1 Alcance

Se auditarán autenticaciones, consultas, onboarding, beneficiarios, transferencias, pagos, cambios de perfil, errores, antifraude, acciones administrativas, configuraciones e integraciones.

### 13.2 Diseño

- asíncrona;
- cola dedicada;
- append-only;
- WORM;
- sin permisos update/delete para la aplicación;
- enmascaramiento;
- SIEM;
- correlation ID y transaction ID;
- acceso restringido.

### 13.3 Falla

No bloqueará automáticamente una operación ya aceptada. Se usarán Outbox, cola, DLQ, reintentos, alertas y reconciliación.

### 13.4 Retención

No se fijarán tres meses sin validación legal. Puede ser insuficiente para banca. Se definirá una política por tipo de registro alineada con normativa vigente.

---

## 14. Autenticación

- OAuth 2.0.
- OpenID Connect.
- Authorization Code Flow + PKCE para SPA y móvil.
- No Implicit Flow.
- Tokens opacos.
- Introspection.
- Refresh token rotation.
- Detección de reutilización.
- Revocación.
- Sesión asociada a dispositivo.
- MFA basado en riesgo.

### 14.1 Duración

Un access token de 30 segundos es demasiado corto como valor general. Propuesta:

- access token: 5–10 min;
- OTP/challenge: 30–90 s;
- refresh token: rotativo, revocable y de mayor duración;
- timeout por inactividad y duración absoluta.

### 14.2 Almacenamiento

**Web:** cookie HttpOnly, Secure, SameSite mediante BFF; evitar localStorage.  
**Móvil:** iOS Keychain y Android Keystore; nunca SQLite, SharedPreferences o DB local común para tokens.

### 14.3 Factores

- contraseña;
- biometría local;
- OTP;
- push approval futuro;
- passkeys futuro.

La biometría desbloquea material protegido localmente. Operaciones de riesgo usan step-up del servidor.

---

## 15. Onboarding y KYC

### 15.1 Flujo

1. Consentimiento.
2. Captura de documento.
3. Validación documental.
4. Registro Civil.
5. Selfie.
6. Liveness activa.
7. Comparación facial.
8. Anti-spoofing/deepfake.
9. AML/listas restrictivas.
10. Creación o vinculación.
11. Registro de dispositivo.
12. Configuración de credenciales.
13. Activación.

### 15.2 Proveedores

Se evaluarán AWS y Azure considerando precisión, residencia, liveness, costo, contratos, evidencia y eliminación.

### 15.3 Biometría

- no conservar imágenes o plantillas salvo necesidad legal;
- mantener resultados y evidencia mínima;
- evaluación de impacto;
- consentimiento explícito;
- retención mínima;
- revisión manual excepcional;
- RBAC y auditoría.

---

## 16. Antifraude

- reglas;
- scoring;
- device fingerprint;
- ubicación aproximada;
- reputación IP;
- velocity checks;
- montos;
- beneficiario nuevo;
- comportamiento;
- límites diarios y por operación;
- periodo de enfriamiento.

Decisiones:

- riesgo bajo: continuar;
- medio: step-up;
- alto: revisión o rechazo;
- toda decisión auditable.

---

## 17. Frontend web

- React.
- TypeScript.
- Microfrontends.
- Web BFF.
- CSP.
- protección XSS/CSRF.
- CDN/WAF.
- design system.
- observabilidad.
- feature flags.

Se justificará que microfrontends apoyan independencia de dominios y equipos, pero añaden complejidad y requieren gobierno.

---

## 18. Aplicación móvil

Opciones exigidas:

1. Flutter.
2. React Native.

Selección: **Flutter**.

Justificación:

1. Base común para iOS/Android.
2. Buen rendimiento y control visual.
3. Integración con capacidades nativas.
4. Ecosistema maduro de biometría y almacenamiento seguro.

Aclaración: Flutter compila para cada plataforma, pero no equivale a desarrollar dos aplicaciones nativas separadas.

Controles:

- Keychain/Keystore;
- biometría;
- device binding;
- pinning con rotación;
- root/jailbreak;
- ofuscación;
- attestation;
- bloqueo por versión;
- caché local cifrada y mínima.

---

## 19. AWS e infraestructura híbrida

### 19.1 Región

“south east 1” no es una región válida. Se considerará inicialmente **South America (São Paulo), `sa-east-1`**, validando latencia y residencia.

### 19.2 Conectividad

- Direct Connect principal;
- VPN Site-to-Site redundante como respaldo;
- doble túnel;
- rutas redundantes;
- monitoreo.

### 19.3 Cuentas y ambientes

- Development.
- QA.
- Staging.
- Certification.
- Production.
- Security/Log Archive.
- DR según diseño.

### 19.4 Servicios AWS preliminares

- Route 53.
- CloudFront.
- WAF.
- API Gateway.
- ALB.
- EKS.
- ECR.
- Aurora/RDS.
- ElastiCache.
- SQS.
- SNS/EventBridge.
- SES.
- S3.
- KMS.
- Secrets Manager.
- CloudWatch.
- GuardDuty.
- Security Hub.
- CloudTrail.
- AWS Backup.
- Direct Connect/VPN.

---

## 20. HA y DR

### 20.1 Objetivos preliminares

- SLA: 99,95 %.
- RTO: 1 hora.
- RPO: 5 min o menor para datos propios.
- RPO cercano a cero para operaciones registradas en Core.

Se presentarán como propuesta, pues el enunciado no fija valores.

### 20.2 HA

- Multi-AZ;
- mínimo dos réplicas de servicios críticos;
- balanceo;
- anti-affinity;
- PDB;
- autoscaling;
- base Multi-AZ;
- Redis failover;
- circuit breakers;
- bulkheads;
- timeouts;
- graceful degradation.

### 20.3 DR

- warm standby o pilot light;
- backups cifrados;
- copia entre regiones;
- IaC;
- imágenes replicadas;
- runbooks;
- pruebas periódicas;
- DNS failover.

### 20.4 Degradación

Si el Core falla:

- datos no críticos cacheados con marca de antigüedad;
- saldo nunca cacheado como actual;
- transferencias bloqueadas o pendientes solo con garantías;
- mensaje claro;
- circuit breaker;
- sin retries agresivos.

---

## 21. Kubernetes y auto-healing

- Amazon EKS.
- Multi-AZ.
- Managed Node Groups/Fargate según caso.
- namespaces.
- Network Policies.
- Pod Security Standards.
- IAM Roles for Service Accounts.
- Secrets Manager.
- liveness, readiness y startup probes.
- reinicio y rescheduling.
- HPA.
- PDB.
- rolling updates.

No se reiniciará un pod por cualquier error funcional; las probes evitarán loops.

### 21.1 GitOps

- Terraform.
- Argo CD.
- Canary deployments.
- aprobación controlada.
- rollback definido.

---

## 22. DevSecOps

Pipeline:

1. lint;
2. pruebas unitarias;
3. SAST;
4. SCA;
5. secretos;
6. IaC scan;
7. container scan;
8. SBOM;
9. firma;
10. integración;
11. DAST;
12. quality gate;
13. publicación;
14. despliegue;
15. validación post-deploy.

Shift-left en IDE, pre-commit, pre-push, CI y registro.

Secretos:

- `.env` solo para referencias o configuración no sensible;
- AWS Secrets Manager;
- KMS;
- rotación;
- IAM;
- prohibición de secretos en Git.

Promoción:

- Dev/QA automática.
- Staging/Certification/Production manual.
- separación de funciones.

---

## 23. Observabilidad

- CloudWatch.
- Grafana.
- solución de trazas distribuida.
- SIEM.

Cada operación tendrá:

- correlation ID;
- transaction ID;
- idempotency key;
- trace ID;
- referencia pseudonimizada;
- canal.

### 23.1 Métricas de negocio

- transferencias exitosas;
- duplicados;
- tiempo de procesamiento;
- pendientes;
- rechazos antifraude;
- fallos de notificación;
- onboarding.

### 23.2 Métricas técnicas

- latencia;
- errores;
- disponibilidad;
- saturación;
- profundidad y edad de cola;
- cache hit ratio;
- conexiones al Core;
- circuit breaker;
- base de datos;
- fallos de autenticación.

Alertas críticas ante duplicados no controlados, DLQ creciente, auditoría degradada, Core caído y anomalías de seguridad.

---

## 24. Notificaciones

- correo principal: Amazon SES;
- push secundario: Firebase Cloud Messaging;
- SNS/EventBridge + SQS para orquestación.

Eventos:

- inicio de sesión;
- dispositivo nuevo;
- transferencia;
- pago;
- cambio de credenciales;
- beneficiario;
- seguridad.

La transacción no se revierte por fallo de notificación. Se usarán reintentos, DLQ, preferencias y proveedor alterno.

---

## 25. Seguridad

- Zero Trust;
- mínimo privilegio;
- segregación de funciones;
- TLS;
- mTLS o identidad fuerte entre servicios críticos;
- WAF;
- rate limiting;
- DDoS protection;
- KMS;
- Secrets Manager;
- masking;
- RBAC/ABAC;
- private subnets;
- network segmentation;
- threat modeling;
- backups inmutables;
- gestión de vulnerabilidades;
- hardening;
- rotación.

Estándares:

- Ley Orgánica de Protección de Datos Personales de Ecuador;
- normativa financiera aplicable;
- Código Orgánico Monetario y Financiero;
- ISO 27001;
- NIST CSF;
- CIS;
- OWASP ASVS;
- OWASP MASVS;
- OWASP API Security Top 10;
- OAuth 2.0 Security BCP;
- OpenID Connect;
- AML/KYC.

PCI DSS quedará fuera del alcance directo mientras no se procesen tarjetas.

---

## 26. Protección de datos

- privacidad desde el diseño;
- minimización;
- finalidad;
- consentimiento/base legal;
- transparencia;
- derechos del titular;
- retención;
- eliminación segura;
- contratos con encargados;
- evaluación de impacto biométrico;
- transferencias internacionales;
- gestión de incidentes.

No se asumirán tiempos legales sin verificación vigente.

---

## 27. Costos

Se estimarán tres escenarios:

1. MVP.
2. Crecimiento medio.
3. Alta demanda.

Rubros:

- EKS;
- cómputo;
- balanceadores;
- PostgreSQL;
- Redis;
- mensajería;
- almacenamiento;
- observabilidad;
- seguridad;
- backups/DR;
- SES/FCM;
- biometría;
- validación documental;
- conectividad híbrida;
- licencias.

FinOps:

- tags;
- ownership;
- cost allocation;
- autoscaling;
- lifecycle policies;
- costo por usuario y transacción;
- revisión mensual.

No se propondrán compromisos de consumo al inicio.

---

## 28. Diagramas C4

### 28.1 Contexto

Actores y sistemas:

- Cliente.
- Soporte.
- Antifraude.
- Auditor.
- Banca BP.
- Core.
- Sistema complementario.
- IdP.
- Registro Civil.
- Proveedor biométrico.
- Red interbancaria.
- Servicios básicos.
- Correo.
- Push.
- SIEM.

Reglas: relaciones explicativas, límites claros, sin componentes internos.

### 28.2 Contenedores

- SPA React.
- Flutter.
- CDN/WAF.
- API Gateway.
- BFF.
- microservicios.
- mensajería.
- Redis.
- PostgreSQL.
- auditoría.
- documentos.
- OAuth/OIDC.
- integraciones.
- monitoreo.
- EKS.

Reglas: responsabilidad, tecnología, conexiones, síncrono/asíncrono y zonas de confianza.

### 28.3 Componentes

Toda la solución con mayor detalle en transferencias:

- Controllers/API.
- Application services.
- Domain services.
- Orquestador.
- State machine.
- Idempotency manager.
- Antifraud adapter.
- Core adapter.
- Outbox publisher.
- Inbox consumer.
- Repository.
- Cache adapter.
- Notification publisher.
- Audit publisher.
- Document generator.
- Circuit breaker.
- Observability.

### 28.4 Archivos

- `01-c4-context.drawio`
- `02-c4-container.drawio`
- `03-c4-component.drawio`

Exportaciones PNG o SVG para el PDF.

---

## 29. ADR

Cada decisión incluirá contexto, decisión, mínimo dos fundamentos, alternativas, ventajas, desventajas, riesgos, mitigaciones e impacto.

ADR previstos:

- AWS.
- híbrida.
- microservicios.
- DDD.
- BFF.
- React/microfrontends.
- Flutter/React Native.
- OAuth/OIDC + PKCE.
- tokens opacos.
- SQS/SNS vs Kafka.
- Redis.
- cache-aside.
- PostgreSQL.
- ownership por esquema.
- Saga.
- Outbox/Inbox.
- idempotencia multicapa.
- auditoría inmutable.
- EKS.
- Terraform/Argo.
- Canary.
- Multi-AZ.
- DR.
- CloudWatch/Grafana.
- SES/FCM.
- biometría externa.
- antifraude.
- REST + eventos.
- OpenAPI/AsyncAPI.
- WORM.

---

## 30. Estructura del PDF

1. Portada.
2. Control de versiones.
3. Índice.
4. Resumen ejecutivo.
5. Problema.
6. Alcance.
7. Supuestos.
8. Requerimientos.
9. Principios.
10. Arquitectura.
11. C4 Contexto.
12. C4 Contenedores.
13. C4 Componentes.
14. Flujos.
15. Autenticación.
16. Onboarding.
17. Caché.
18. Transferencias.
19. Mensajería.
20. Persistencia.
21. Auditoría.
22. Antifraude.
23. HA.
24. DR.
25. Seguridad.
26. Observabilidad.
27. DevSecOps.
28. Normativa.
29. Costos.
30. Riesgos.
31. Roadmap.
32. Trazabilidad.
33. Conclusiones.
34. Glosario.
35. Referencias.

---

## 31. Fases de trabajo

### Fase 0 — Preparación

- consolidar plan;
- estructura de carpetas;
- nomenclatura;
- plantilla ADR;
- matriz de trazabilidad.

**Salida:** fuente de verdad controlada.

### Fase 1 — Requerimientos

- extraer requisitos;
- clasificar funcionales/no funcionales;
- actores;
- integraciones;
- supuestos;
- restricciones;
- conflictos.

**Salida:** todo requisito con ID y tratamiento.

### Fase 2 — Decisiones

- principios;
- alternativas;
- ADR;
- validación BIAN;
- AWS;
- mensajería;
- caché;
- datos;
- DR;
- seguridad.

**Salida:** decisiones justificadas.

### Fase 3 — Dominios

- bounded contexts;
- microservicios;
- ownership;
- APIs;
- eventos;
- estados;
- fallos.

**Salida:** catálogo de servicios, APIs y eventos.

### Fase 4 — Datos, caché y colas

- PostgreSQL;
- auditoría;
- Outbox/Inbox;
- Redis/TTL;
- idempotencia;
- DLQ;
- reintentos.

**Salida:** consistencia y recuperación definidas.

### Fase 5 — Seguridad y cumplimiento

- OAuth/OIDC;
- PKCE;
- tokens;
- MFA;
- onboarding;
- KYC;
- antifraude;
- threat model;
- LOPDP;
- retención.

**Salida:** controles por dato y operación.

### Fase 6 — Infraestructura, HA y DR

- cuentas;
- red;
- EKS;
- Multi-AZ;
- conectividad;
- backups;
- DR;
- RTO/RPO;
- auto-healing;
- degradación.

**Salida:** sin puntos únicos de fallo no tratados.

### Fase 7 — Operación y observabilidad

- logs;
- métricas;
- trazas;
- IDs;
- dashboards;
- alertas;
- SIEM;
- CI/CD;
- GitOps;
- runbooks.

**Salida:** trazabilidad extremo a extremo.

### Fase 8 — Diagramas

- Contexto;
- Contenedores;
- Componentes;
- exportación;
- revisión.

**Salida:** tres diagramas correctos y legibles.

### Fase 9 — Costos, riesgos y evolución

- escenarios;
- costos;
- riesgos;
- mitigaciones;
- roadmap;
- vendor lock-in.

**Salida:** viabilidad económica y evolutiva.

### Fase 10 — Documento

- redacción;
- tablas;
- diagramas;
- referencias;
- índice;
- glosario;
- PDF.

**Salida:** documento completo.

### Fase 11 — Validación

- checklist de criterios;
- coherencia;
- ortografía;
- legibilidad;
- trazabilidad;
- prueba del PDF.

### Fase 12 — GitHub

Estructura:

```text
bp-internet-banking-architecture/
├── README.md
├── docs/
│   ├── plan-trabajo.md
│   ├── arquitectura-bp.pdf
│   └── adr/
├── diagrams/
│   ├── 01-c4-context.drawio
│   ├── 01-c4-context.png
│   ├── 02-c4-container.drawio
│   ├── 02-c4-container.png
│   ├── 03-c4-component.drawio
│   └── 03-c4-component.png
└── LICENSE
```

---

## 32. Trazabilidad inicial

| Requisito | Tratamiento |
|---|---|
| Histórico | Movimientos + Core + caché |
| Transferencias | Orquestador + Core/externos |
| Pagos | Servicio de pagos |
| Dos sistemas de cliente | ACL + normalización |
| Dos notificaciones | SES + FCM |
| SPA | React |
| Multiplataforma | Flutter; React Native evaluada |
| OAuth | OIDC + Code + PKCE |
| Reconocimiento facial | Onboarding externo |
| Biometría | Keychain/Keystore |
| Auditoría | append-only + WORM |
| Clientes frecuentes | Redis + caché local mínima |
| API Gateway | existente |
| HA | Multi-AZ |
| DR | segunda región |
| Monitoreo | CloudWatch + Grafana + SIEM |
| Auto-healing | EKS |
| C4 | Contexto, Contenedores, Componentes |

---

## 33. Riesgos

| Riesgo | Mitigación |
|---|---|
| Sobredimensionar | servicios administrados y crecimiento gradual |
| Core lento | caché selectiva, circuit breaker y bulkhead |
| Duplicados | idempotencia multicapa |
| Proveedor externo falla | timeouts, retry, DLQ y estados pendientes |
| Redis falla | fallback controlado |
| Caída regional | DR |
| Biometría fuera del país | evaluación legal/contractual |
| Token robado | BFF, secure storage y rotación |
| Auditoría perdida | Outbox, cola, DLQ y WORM |
| Complejidad microservicios | estándares, observabilidad y GitOps |
| DB compartida | esquemas y ownership |
| EKS costoso | sizing y FinOps |
| Notificación falla | reintento y proveedor alterno |
| Saldo inconsistente | Core en tiempo real |
| Retries en cascada | políticas y jitter |

---

## 34. Pendientes

1. Normativa financiera específica de BP.
2. Retención legal de auditoría.
3. Residencia y transferencias internacionales.
4. Latencia Ecuador–São Paulo.
5. Contratos del Core.
6. Soporte de referencia única en Core.
7. Capacidades reales del IdP.
8. Proveedor biométrico.
9. RTO/RPO finales.
10. SLA final.
11. Integración interbancaria.
12. Límites antifraude.
13. Costo Direct Connect.
14. Región DR.
15. mTLS/service mesh.
16. Retención de idempotencia.
17. TTL definitivos.
18. Ownership de beneficiarios.
19. Formato de estados de cuenta.
20. Versiones vigentes de estándares.

---

## 35. Criterio de éxito

El trabajo estará completo cuando:

- todos los requisitos estén trazados;
- las decisiones tengan dos fundamentos y alternativas;
- los diagramas C4 sean correctos;
- la arquitectura sea viable para el MVP;
- exista ruta de crecimiento;
- Redis no sea fuente de verdad;
- las transferencias sean idempotentes;
- el Core esté protegido;
- la autenticación siga estándares;
- la biometría cumpla privacidad;
- la auditoría sea íntegra;
- la solución tolere fallos;
- el costo sea razonable;
- el PDF sea claro para públicos técnicos y no técnicos;
- el repositorio contenga PDF y fuentes.

---

## 36. Referencias preliminares

- BIAN Service Landscape.
- TM Forum ODA y API governance como referencia complementaria.
- AWS Global Infrastructure.
- Ley Orgánica de Protección de Datos Personales de Ecuador.
- ISO/IEC 27001.
- NIST CSF.
- CIS Controls.
- OWASP ASVS, MASVS y API Security Top 10.
- OAuth 2.0 y OpenID Connect.
- C4 Model.
- AWS Well-Architected Framework.

---

## 37. Próximo paso

Construir la **matriz completa de requerimientos funcionales y no funcionales**, asignando:

- identificador;
- descripción;
- prioridad;
- origen;
- componente responsable;
- criterio de aceptación;
- riesgo;
- control de seguridad;
- diagrama donde debe aparecer.
