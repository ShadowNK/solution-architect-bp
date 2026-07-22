# Alcance

## Alcance funcional del MVP

### Personas naturales

El MVP está pensado para **personas naturales** e incluye lo siguiente:

| # | Funcionalidad | Dominio |
|---|---|---|
| 1 | Autenticación | Identidad y Acceso |
| 2 | Onboarding móvil (KYC) | Onboarding y KYC |
| 3 | Consulta de datos básicos del cliente | Clientes |
| 4 | Consulta de productos y cuentas | Productos y Cuentas |
| 5 | Consulta de saldo en tiempo real | Productos y Cuentas |
| 6 | Consulta de movimientos | Movimientos |
| 7 | Transferencias entre cuentas propias | Transferencias |
| 8 | Transferencias entre cuentas del mismo banco | Transferencias |
| 9 | Transferencias interbancarias | Transferencias |
| 10 | Pago de servicios básicos | Pagos |
| 11 | Notificaciones por correo | Notificaciones |
| 12 | Notificaciones push | Notificaciones |
| 13 | Descarga de estados de cuenta | Documentos |
| 14 | Generación de comprobantes | Documentos |
| 15 | Gestión de beneficiarios | Beneficiarios |
| 16 | Auditoría integral | Auditoría |
| 17 | Controles antifraude | Riesgo y Antifraude |

### Fuera del MVP

| Capacidades post-MVP | Justificación |
|---|---|
| Transferencias internacionales | Requiere compliance adicional |
| Transferencias recurrentes o programadas | Complejidad de orquestación |
| Pagos QR | Infraestructura física |
| Tarjetas | Dominio diferente |
| Inversiones | Regulación específica |
| Créditos | Regulación específica |
| Banca empresarial | Multi-usuario, aprobaciones |
| Doble aprobación | Solo para empresa |
| Reclamos | Proceso operativo separado |

Lo bueno es que la arquitectura está pensada para que estas capacidades se puedan incorporar más adelante, simplemente agregando nuevos dominios, APIs y eventos.

## Roles del sistema

| Rol | Descripción | Acceso |
|---|---|---|
| Cliente bancario | Persona natural que usa la banca digital | Web + Móvil |
| Operador de soporte | Atiende consultas y problemas | Consola interna |
| Analista antifraude | Revisa transacciones sospechosas | Consola de riesgo |
| Auditor | Revisa registros de auditoría | Consola de auditoría (solo lectura) |
| Administrador de plataforma | Gestiona configuraciones | Panel admin |
| Responsable de seguridad | Supervisa eventos de seguridad | SIEM + Dashboard |

> **Nota:** Depósitos y retiros no son roles del sistema digital. Aparecen como movimientos provenientes del Core, pero no son funciones digitales del MVP.

## Volumen y rendimiento

| Métrica | Valor |
|---|---|
| Usuarios registrados | 1.000 |
| Concurrencia estimada | 100 usuarios simultáneos |
| Consultas promedio | 5 por segundo |
| Transferencias promedio | 3 por segundo |
| Crecimiento anual | 20% — 40% |
| Operación | Nacional |

### Objetivos de respuesta

| Operación | Objetivo máximo |
|---|---|
| Inicio de sesión biométrico | 5 segundos |
| Consulta de saldo | 2 segundos |
| Consulta de movimientos | 4 segundos |
| Transferencia (aceptación) | 10 segundos |
| Notificación | 2 segundos desde el evento |
| Flujo integral | 30 segundos |

> Un detalle importante: para las transferencias interbancarias hay dos tiempos que hay que distinguir. El **tiempo de aceptación** (recepción, validación y registro) y el **tiempo de liquidación** (confirmación del sistema externo). No mantenemos una conexión HTTP abierta durante los procesos que tardan más.
