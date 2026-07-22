# Principios Arquitectónicos

## Principio 1: Arquitectura basada en microservicios

**Decisión:** La solución se implementa como un conjunto de microservicios desplegados independientemente.

**Justificación:**

1. Te permite escalar de forma independiente los dominios que tienen más demanda. Por ejemplo, Transferencias y Notificaciones no necesitan crecer al mismo ritmo.
2. Aíslan los fallos y los ciclos de despliegue: si actualizás Pagos, no afectás la disponibilidad de Consulta de Saldo.

**Alternativa evaluada:** Monolito modular. Es más simple y más económico al principio, pero el ejercicio prioriza desacoplamiento, escalabilidad y segmentación de responsabilidades.

**Impacto:** Va a haber mayor complejidad operativa, pero se mitiga con Kubernetes, GitOps y observabilidad centralizada.

---

## Principio 2: Orientación a dominios (DDD)

**Decisión:** La descomposición se basa en Domain-Driven Design, contrastado con BIAN como referencia de servicios bancarios.

**Justificación:**

1. Los bounded contexts alinean código, datos y responsabilidades bajo un único owner. Esto es clave para que cada equipo pueda trabajar de forma independiente.
2. BIAN te da una taxonomía probada para servicios financieros, lo que facilita la interoperabilidad.

**Alternativa evaluada:** Arquitectura orientada a capas (layers). No es la mejor para microservicios porque tiende a crear acoplamiento entre dominios.

---

## Principio 3: Event-driven para procesos asíncronos

**Decisión:** Los procesos secundarios (auditoría, notificaciones, documentos, invalidación de caché) se ejecutan de forma asíncrona mediante eventos.

**Justificación:**

1. Esto desacopla las transferencias de la auditoría, las notificaciones y los documentos. Si falla la notificación, no se bloquea una transferencia.
2. Permiten reintentos, DLQ y recuperación sin que el usuario se entere.

**Alternativa evaluada:** Flujo totalmente síncrono. Se descartó porque genera demasiado acoplamiento y propaga los fallos.

---

## Principio 4: API-first

**Decisión:** Toda interacción entre componentes se define mediante contratos OpenAPI/AsyncAPI antes de la implementación.

**Justificación:**

1. Te permite desarrollar en paralelo el frontend y el backend, porque ambos saben de antemano qué esperar.
2. Facilita la generación de clientes, mocks y tests de contrato.

---

## Principio 5: Cloud-native con integración híbrida

**Decisión:** La solución se despliega en AWS (EKS) pero se integra con el Core bancario on-premise.

**Justificación:**

1. AWS ofrece servicios gestionados que te sacan de encima mucha carga operativa.
2. El Core on-premise no se puede migrar, así que la conectividad híbrida (Direct Connect / VPN) es obligatoria.

**Alternativa evaluada:** Migración completa del Core. No es viable por el costo y el riesgo operativo que implica.

---

## Principio 6: BFF por canal

**Decisión:** Se implementan Backend for Frontend (BFF) separados para web y móvil.

**Justificación:**

1. Adaptan las respuestas de los microservicios a lo que realmente necesita cada canal.
2. Reducen el acoplamiento y evitan exponer servicios internos al frontend.

**Alternativa evaluada:** Un solo API Gateway genérico. Es menos flexible para permitir la evolución independiente de cada canal.

---

## Principio 7: Consistencia eventual controlada

**Decisión:** Entre dominios se maneja consistencia eventual; dentro de un dominio, consistencia fuerte.

**Justificación:**

1. Si forzás la consistencia fuerte entre dominios, generás acoplamiento y bajás la disponibilidad. No queremos eso.
2. Para las operaciones financieras, la consistencia dentro del dominio Transferencias es crítica: el débito y el crédito tienen que ocurrir en la misma transacción.

---

## Principio 8: Seguridad por diseño

**Decisión:** Zero Trust, mínimo privilegio y segregación de funciones en todas las capas.

**Justificación:**

1. La naturaleza financiera del sistema exige una protección robusta contra fraude y acceso no autorizado. No hay atajos acá.
2. Las regulaciones (LOPDP, ISO 27001, OWASP) lo exigen como requisito mínimo, así que no es negociable.
