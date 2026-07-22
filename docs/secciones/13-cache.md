# Caché

## Servicio

**Amazon ElastiCache Redis** (Multi-AZ con réplica)

## Principio fundamental

Acá va una regla de oro que no podés perder de vista: Redis es una **optimización** y **no** una fuente de verdad. O sea, nunca —jamás— almacenás en Redis datos que no estén primero en el Core o en PostgreSQL. Si Redis se cae, el sistema sigue funcionando. Esa es la idea.

## Usos principales

| Uso | Descripción |
|---|---|
| Caché distribuida | Reducir latencia en consultas frecuentes |
| Idempotencia temporal | Lock de corta duración para prevención de duplicados |
| Rate limiting | Control de tasa de solicitudes por usuario |
| Locks de corta duración | Coordinación transitoria entre instancias |
| Coordinación transitoria | Bloqueo de recursos compartidos |
| Protección contra cache stampede | Refresh-ahead y single-flight |

## Política de caché por tipo de dato

| Dato | Estrategia | TTL | Justificación |
|---|---|---|---|
| Catálogos (proveedores, tipos) | Cache-aside + refresh-ahead | 30-60 min | Cambian raramente |
| Datos básicos poco variables | Cache-aside | 5-15 min | Nombre, email, teléfono |
| Productos bancarios | Cache-aside | 2-5 min | Cuentas, saldos referencial |
| Movimientos recientes | Cache-aside + invalidación | Hasta 5 min | Últimos 10-20 movimientos |
| Saldos | **Sin caché funcional** | Tiempo real | Siempre consulta Core |
| Idempotencia | Registro temporal | 1-24 horas | Prevención de duplicados |
| Lock | Coordinación breve | Segundos | No horas |

## Estrategias de caché

### Cache-aside (Lazy Loading)

```
Servicio → ¿Está en Redis? → Sí → Retorna valor
                    ↓
                    No → Consulta Core/DB → Guarda en Redis → Retorna valor
```

**Ventajas:**
1. Solo cacheás lo que realmente se solicita — no desperdicias memoria con datos que nadie pidió
2. Si Redis se cae, no pasa nada: el servicio sigue andando con fallback al Core
3. El TTL se maneja solo, así que no tenés que preocuparte por la expiración

### Invalidación por eventos

```
Transferencia completada → EventBridge → Invalidar caché de movimientos
```

**Justificación:**
1. Así mantenemos la consistencia eventual — cuando se completa una transferencia, invalidamos la caché de movimientos
2. Evitamos que aparezcan datos desactualizados en operaciones financieras, que es algo que no queremos ni en pedo

### Refresh-ahead

```
Catálogos → Se refrescan antes de expirar → Nunca miss en consulta
```

### Jitter en TTL

```
TTL base: 300s → TTL real: 300s ± 30s (aleatorio)
```

**Justificación:** Esto es clave para evitar el cache stampede — si todos los servicios refrescan al mismo tiempo, se te cae Redis. Con el jitter, cada uno lo hace en un momento distinto.

### Single-flight

```
Múltiples solicitudes del mismo dato → Solo una consulta al Core → Resultado compartido
```

### Fallback al Core

```
Redis falla → Circuito se abre → Consulta directa al Core → Degradación elegante
```

## Seguridad en caché

| Regla | Implementación |
|---|---|
| Nunca tokens | No almacenar access/refresh tokens |
| Nunca contraseñas | No almacenar credenciales |
| Nunca OTP | No almacenar códigos de verificación |
| Nunca biometría | No almacenar datos biométricos |
| Cifrado en tránsito | TLS entre servicios y Redis |
| Cifrado en reposo | ElastiCache encryption at rest |
| Autenticación | Auth tokens del clúster |
| Minimización | Solo datos necesarios, sin PII excesivo |

## Disponibilidad

**Opción principal:** ElastiCache Redis/Valkey Multi-AZ con réplica y failover.

**Topología inicial:** Empezamos con primaria-réplica para mantener el costo bajo al principio.
**Evolución:** A medida que el volumen crezca, escalamos a clúster Multi-AZ.

**Si Redis se llega a caer:**
1. Se abre el circuit breaker automáticamente
2. Se consulta directo al Core
3. Sí, la latencia aumenta, pero el servicio sigue disponible — no se cae nada
4. Se dispara una alerta automática para que el equipo se entere
