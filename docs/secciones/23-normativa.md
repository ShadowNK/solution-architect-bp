# Normativa y Cumplimiento

## Regulaciones aplicables

### Ley Orgánica de Protección de Datos Personales de Ecuador (LOPDP)

| Principio | Implementación |
|---|---|
| Consentimiento | Términos claros antes de onboarding |
| Finalidad | Datos usados solo para los fines declarados |
| Minimización | Solo datos necesarios para el servicio |
| Calidad | Datos actualizados, mecanismo de corrección |
| Seguridad | Cifrado, acceso restringido, auditoría |
| Responsabilidad | Evaluación de impacto de privacidad |
| Transferencias internacionales | Evaluación legal de residencia de datos |

### Código Orgánico Monetario y Financiero

| Requisito | Implementación |
|---|---|
| Registro de operaciones | Auditoría append-only, WORM |
| Notificación de movimientos | Sistema de notificaciones dual (correo + push) |
| Control de transacciones | Límites, antifraude, monitoreo |
| Reserva de información | Acceso restringido, enmascaramiento |

### Normativa financiera específica

| Aspecto | Cumplimiento |
|---|---|
| KYC (Know Your Customer) | Onboarding con verificación documental y biométrica |
| AML (Anti-Money Laundering) | Listas restrictivas, monitoreo de patrones |
| CFT (Combating Financing of Terrorism) | Verificación PEP, listas internacionales |
| Retención de registros | Políticas por tipo de registro |

## Estándares de seguridad

### ISO/IEC 27001

| Dominio | Aplicación |
|---|---|
| Organización | Política de seguridad, roles y responsabilidades |
| Personas | Capacitación, concientización |
| Activos | Clasificación de datos, gestión de activos |
| Controles | Medidas de seguridad documentadas |
| Operaciones | Gestión de incidentes, continuidad |
| Cumplimiento | Auditorías, revisiones periódicas |

### NIST Cybersecurity Framework

| Función | Actividades |
|---|---|
| Identificar | Asset management, risk assessment |
| Proteger | Access control, data security, maintenance |
| Detectar | Monitoring, anomaly detection |
| Responder | Response planning, communications |
| Recuperar | Recovery planning, improvements |

### CIS Controls

| Nivel | Controles |
|---|---|
| Básico | Inventory, controlled access, secure config |
| Organizacional | Training, incident response |
| Technical | Vulnerability management, penetration testing |

### OWASP

| Estándar | Aplicación |
|---|---|
| ASVS | Verificación de seguridad de aplicaciones web |
| MASVS | Verificación de seguridad de apps móviles |
| API Security Top 10 | Protección contra las 10 amenazas más comunes |

### OAuth 2.0 Security BCP

| Recomendación | Implementación |
|---|---|
| Usar PKCE | Authorization Code + PKCE |
| No usar Implicit Flow | Solo Authorization Code |
| Tokens opacos | Introspection en lugar de JWT self-contained |
| Refresh token rotation | Rotación con detección de reutilización |
| State parameter | Protección contra CSRF |

## Evaluación de impacto biométrico

| Pregunta | Respuesta |
|---|---|
| ¿Se almacenan imágenes? | No, solo resultado (match/no-match) |
| ¿Se almacenan plantillas? | No, solo hash del resultado |
| ¿Consentimiento explícito? | Sí, antes de captura |
| ¿Retención mínima? | Eliminación automática según política |
| ¿Acceso restringido? | Solo servicio autorizado |
| ¿Revisión manual? | Solo excepcional, bajo sospecha |

## PCI DSS

De momento esto queda **fuera del alcance directo**, porque no estamos procesando tarjetas de crédito ni débito. Ahora bien, si en el futuro se llegara a agregar esa funcionalidad, vamos a tener que sentarnos a evaluar el cumplimiento de PCI DSS a fondo.

## Auditorías

| Tipo | Frecuencia | Responsable |
|---|---|---|
| Interna de seguridad | Trimestral | Equipo de seguridad |
| Externa de cumplimiento | Anual | Auditor externo |
| Penetration testing | Anual | Empresa especializada |
| Revisión de código | Continua | SAST/SCA en pipeline |
| Revisión de infraestructura | Mensual | Equipo de plataforma |
