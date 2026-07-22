# Diagrama C4 de Contenedores

> **Audiencia:** Técnica (DevOps, SRE, tech leads, QA automatizado, DBAs)
> **Archivo:** `diagrams/02-c4-contenedores.drawio`
> **Nivel de detalle:** Medio — aplicaciones, bases de datos, mensajería, infraestructura

![Diagrama C4 de Contenedores — Banca por Internet BP](imagenes/02-c4-contenedores.drawio.svg)

---

## ¿Qué es este diagrama y para qué sirve?

Si el diagrama anterior era la foto desde el satélite, este es el **plano de la casa**. Acá abrimos la caja negra y vemos qué hay adentro: qué tecnologías usamos, cómo están organizadas las capas de red, y cómo viajan los datos de un lado al otro.

Un "contenedor" en C4 no tiene nada que ver con Docker (aunque puede serlo). Es simplemente cualquier **pieza desplegable** del sistema: una app web, una API, una base de datos, una cola de mensajes, un bucket de S3. Cada pieza tiene su tecnología y su trabajo.

Este diagrama es para los que construyen y mantienen el sistema. Si sos DevOps, SRE, o tech lead, esto es lo que necesitás ver.

---

## Cómo está organizado

El diagrama tiene **tres zonas de confianza**, como las capas de una cebolla. Cada capa es más segura que la anterior:

```
┌─────────────────────────────────────────────────────┐
│                  ZONA PÚBLICA                       │
│        (lo que el usuario ve y toca)                │
│                                                     │
│   ┌─────────────┐  ┌─────────────┐                 │
│   │ SPA React   │  │ App Flutter │                 │
│   └──────┬──────┘  └──────┬──────┘                 │
│          └────────┬───────┘                        │
│              ┌────▼────┐                           │
│              │CloudFront│                           │
│              │+ WAF     │                           │
│              └────┬────┘                           │
├───────────────────┼─────────────────────────────────┤
│                  ZONA DMZ                           │
│        (el filtro entre afuera y adentro)           │
│              ┌────▼────┐                           │
│              │Route 53 │                           │
│              └────┬────┘                           │
│              ┌────▼────┐                           │
│              │  ALB    │                           │
│              └────┬────┘                           │
│              ┌────▼────┐                           │
│              │API GW   │                           │
│              └────┬────┘                           │
├───────────────────┼─────────────────────────────────┤
│              ZONA PRIVADA — AWS EKS                 │
│              (el corazón de todo)                   │
│                                                     │
│  ┌─────────┐  ┌─────────┐                          │
│  │ Web BFF │  │Mobile BFF│                          │
│  └────┬────┘  └────┬────┘                          │
│       └──────┬─────┘                               │
│   ┌──────────▼──────────┐                          │
│   │  13 Microservicios  │                          │
│   └──────────┬──────────┘                          │
│              │                                      │
│   ┌──────┬───▼───┬──────┐                          │
│   │Aurora│ Redis │ SQS  │                          │
│   │  PG  │       │+ EB  │                          │
│   └──────┴───────┴──────┘                          │
└─────────────────────────────────────────────────────┘
```

**La regla de oro:** Todo lo que entra al sistema pasa por las tres capas en orden. Pública → DMZ → Privada. No hay atajos. Si algo llega directo a la zona privada, algo está muy mal.

---

## Zona Pública — Donde está el usuario

Esta es la parte de internet. Es donde vive el cliente y donde empieza todo.

### La app web (React)

| Qué es | Detalle |
|---|---|
| **Tecnología** | React + TypeScript, organizada en microfrontends |
| **Qué hace** | La app que el cliente abre en el navegador |
| **Seguridad** | CSP (qué scripts puede cargar), protección contra XSS y CSRF |
| **Cómo llega** | No se sirve desde el backend. Va por CDN/WAF → ALB → API Gateway |

**¿Por qué microfrontends?** Porque es como tener varias mini-aplicaciones dentro de una. Si el módulo de "Pagos" se rompe, "Transferencias" sigue funcionando. Equipo A puede desplegar sin esperar a equipo B.

### La app móvil (Flutter)

| Qué es | Detalle |
|---|---|
| **Tecnología** | Flutter — un solo código para iOS y Android |
| **Qué hace** | App nativa con acceso a Face ID, huella, cámara |
| **Seguridad** | Las credenciales se guardan en Keychain (iOS) o Keystore (Android). Detecta si el celular está rooteado |
| **Cómo llega** | HTTPS directo a la API Gateway |

**¿Por qué Flutter?** Porque con un solo codebase tenés app para los dos sistemas operativos, con rendimiento nativo. La biometría se conecta directo al hardware del celular.

### CloudFront + WAF

| Qué es | Detalle |
|---|---|
| **Qué hace** | CDN global + firewall. Reparte contenido estático y filtra ataques |
| **Protege contra** | DDoS, inyección SQL, XSS, rate limiting por IP |
| **Caché** | JS, CSS e imágenes se cachean en edge locations — el usuario descarga rápido |

---

## Zona DMZ — El filtro

La DMZ es la **zona intermedia** entre internet y la red privada. Piensa en ella como la recepción de un edificio: te filtra, te autentica, y te dice a qué piso ir.

### Route 53

| Qué es | Detalle |
|---|---|
| **Qué hace** | DNS administrado + failover automático |
| **En la práctica** | Si la región principal se cae, Route 53 redirige todo a la segunda región sin que nadie haga nada |

### ALB (Application Load Balancer)

| Qué es | Detalle |
|---|---|
| **Qué hace** | Distribuye el tráfico, verifica que todo esté sano, termina la conexión HTTPS |
| **Multi-AZ** | Sí — manda tráfico a dos zonas de disponibilidad distintas |
| **Health checks** | Antes de mandar un request a un pod, verifica que esté vivo. Si no, lo salta |

### API Gateway

| Qué es | Detalle |
|---|---|
| **Qué hace** | Rate limiting (cuántos requests por minuto), autenticación (¿quién sos?), routing (¿a dónde vas?) |
| **Seguridad** | Valida JWT, aplica throttling por cliente |
| **Routing** | Si venís de web, te manda al Web BFF. Si venís de la app, al Mobile BFF |

**El flujo completo de entrada:**
```
Vos → HTTPS → CloudFront/WAF → ALB (acá se termina el HTTPS) → API Gateway (te autentica) → BFF
```

---

## Zona Privada — Donde vive la lógica

Esta es la zona interna, dentro de un **cluster EKS** (Kubernetes gestionado por AWS). Acá está todo lo que hace el trabajo pesado.

### Los BFFs (Backend for Frontend)

| BFF | Para quién | Qué hace distinto |
|---|---|---|
| Web BFF | La app en el navegador | Manda más datos, menos frecuente — el usuario tiene pantalla grande y wifi |
| Mobile BFF | La app en el celular | Manda menos datos, más frecuente — la batería y los datos móviles son limitados |

**¿Para qué sirven?** Los BFFs son como traductores. Los microservicios internos expone datos genéricos, y el BFF los adapta para cada canal. Web puede mostrar una tabla de 50 movimientos; móvil muestra los últimos 10. Los microservicios no necesitan saber quién está mirando.

### Los 13 microservicios

Cada microservicio es un **dominio de negocio** (DDD). No es una capa técnica, es una área de responsabilidad:

| Dominio | Qué maneja | Protocolo |
|---|---|---|
| Identidad y Acceso | Login, sesiones, MFA | REST |
| Clientes | Perfil, datos personales | REST |
| Productos y Cuentas | Saldos, cuentas, adaptador al Core | REST |
| Movimientos | Historial, estados de cuenta | REST |
| Beneficiarios | Las cuentas a las que podés mandar plata | REST |
| Transferencias | El más complejo — usa Saga y máquina de estados | REST + Eventos |
| Pagos | Pago de servicios, adaptadores de proveedores | REST + Eventos |
| Onboarding KYC | Registro de nuevos clientes con verificación | REST |
| Antifraude | Evaluación de riesgo en tiempo real | REST |
| Notificaciones | Emails y pushes | Eventos |
| Auditoría | Registro inmutable de todo lo que pasa | Eventos |
| Documentos | Comprobantes PDF, estados de cuenta | Eventos |
| BFF | Los dos traductores de arriba | REST |

**¿Cómo se comunican entre sí?** Principalmente de forma **asíncrona**, usando eventos en EventBridge. Solo hablan por REST cuando necesitan una respuesta inmediata (como validar si una cuenta destino existe antes de transferir).

### Mensajería

| Servicio | Para qué | Garantía |
|---|---|---|
| **SQS** | Colas de salida: auditoría, notificaciones, documentos, antifraude | At-least-once |
| **EventBridge** | Eventos entre dominios, invalidación de caché | At-least-once |

**Cómo funciona en la práctica:**
- Cada cola tiene una **DLQ** (cola de respaldo). Si un mensaje falla 3 veces, va a la DLQ para que alguien lo revise manualmente.
- Los reintentos usan **exponential backoff + jitter** — cada vez esperan un poco más, y se le agrega un factor aleatorio para que todos los servicios no se "lanzan" al mismo tiempo.
- Para auditoría usamos **SQS FIFO** porque el orden importa.

**Ejemplo de flujo asíncrono:**
```
Transferencias publica evento → SQS lo recibe → Auditoría lo registra → Notificaciones manda email/push
```

### Almacenamiento

| Servicio | Para qué | Configuración |
|---|---|---|
| **Aurora PostgreSQL** | Base de datos principal | Multi-AZ (si una zona se cae, la otra toma el control), esquemas separados por dominio |
| **ElastiCache Redis** | Caché + locks distribuidos | Multi-AZ, réplica de lectura |
| **S3** | Documentos (comprobantes, estados de cuenta) | Cifrados, con URLs que expiran, borrado automático después de un tiempo |

**Lo de los esquemas por dominio es clave:** Cada dominio tiene su propia sección en la base de datos. El dominio de Transferencias no puede tocar la tabla de Pagos. Si un dominio crece mucho, se puede separar en su propia instancia de PostgreSQL sin tocar a los demás.

**Redis tiene varios trabajos:**
- Caché de datos que se consultan seguido (saldos, perfil)
- Lock distribuido (para que dos transferencias no debiten la misma plata al mismo tiempo)
- Registro temporal de keys de idempotencia
- Rate limiting distribuido

### Los sistemas externos

| Sistema | Protocolo | Cómo lo protegemos |
|---|---|---|
| Core Bancario | REST | Circuit Breaker + timeout + retry |
| Proveedor Identidad | OAuth 2.0 | Validación de token + refresh de JWKS |
| SES (email) | SMTP/API | Retry + DLQ |
| FCM (push) | HTTP/2 | Retry + DLQ |
| Red Interbancaria | Protocolo específico | Circuit Breaker + timeout extendido + bulkhead |
| SIEM | Eventos async | Cola dedicada — no bloquea nada |

---

## Cómo se conecta todo

| De | A | Protocolo | Tipo | Protección |
|---|---|---|---|---|
| SPA | CDN/WAF | HTTPS | Síncrono | WAF |
| CDN/WAF | ALB | HTTPS | Síncrono | Anti-DDoS |
| ALB | API Gateway | HTTPS | Síncrono | TLS |
| API Gateway | BFFs | REST | Síncrono | JWT + rate limit |
| BFFs | Microservicios | REST | Síncrono | Auth interna |
| Microservicios | PostgreSQL | SQL | Síncrono | Connection pool + retry |
| Microservicios | Redis | Redis | Síncrono | Connection pool + TTL |
| Microservicios | SQS | HTTPS | Asíncrono | DLQ + retry |
| SQS | SES/FCM | API | Asíncrono | DLQ |
| Microservicios | Core | REST | Síncrono | Circuit Breaker |
| Microservicios | Interbancaria | Protocolo propio | Síncrono | Circuit Breaker + bulkhead |

---

## Por qué elegimos lo que elegimos

| Decisión | Elegimos | Alternativa | Por qué |
|---|---|---|---|
| Orquestación | EKS | ECS Fargate | Más control, Kubernetes es estándar, portabilidad |
| Base de datos | Aurora PostgreSQL | RDS vanilla | HA nativo, escala mejor, mejor performance |
| Caché | Redis | Memcached | Tiene más estructuras de datos, persiste, tiene pub/sub |
| CDN | CloudFront | Cloudflare | Se integra nativamente con AWS, WAF incluido |
| DNS | Route 53 | CloudDNS | Failover automático, health checks integrados |
| Mensajería | SQS + EventBridge | Kafka | Más barato de operar, managed, suficiente para 3 TPS |
