# Problema

## Contexto del ejercicio

Imaginate que te contrataron como arquitecto de soluciones en una entidad que se llama **BP**. Tu misión es diseñar un sistema de banca por internet. Los usuarios van a poder hacer tres cosas principales:

- Acceder al **histórico de sus movimientos**
- Realizar **transferencias** entre cuentas propias e interbancarias
- Realizar **pagos** entre cuentas propias e interbancarias

## Fuentes de datos

Toda la información del cliente viene de **2 sistemas**:

1. **Plataforma Core** — acá está la info básica del cliente, los movimientos y los productos
2. **Sistema complementario** — complementa la información del cliente cuando se necesita más detalle

## Notificaciones

La norma exige que los usuarios se enteren de los movimientos que ocurren en sus cuentas, así que el sistema tiene que usar **sistemas externos o propios de envío de notificaciones, mínimo 2**.

## Frontend

El sistema va a tener **2 aplicaciones**:

1. **SPA** (Single Page Application) — la versión web
2. **Aplicación móvil** — desarrollada en un framework multiplataforma (hay que mencionar 2 opciones y justificar por cuál nos vamos)

## Autenticación

Las dos aplicaciones van a autenticar a los usuarios usando el estándar **OAuth 2.0**. La compañía ya tiene un producto que se puede configurar para esto, pero hay que recomendar el mejor flujo de autenticación según el estándar.

## Onboarding

El proceso de onboarding para nuevos clientes en la app móvil usa **reconocimiento facial**. La arquitectura tiene que contemplar esto como parte del flujo de autorización y autenticación. Una vez que el usuario pasa el Onboarding, ya puede entrar al sistema con usuario y clave, huella o algún otro método.

## Auditoría y caché

Acá hay dos cosas importantes:

- El sistema tiene una **base de datos de auditoría** que registra todas las acciones del cliente
- Cuenta con un mecanismo de **persistencia de información para clientes frecuentes**
- Hay que proponer una alternativa basada en patrones de diseño que relacione los componentes que deberían interactuar

## Capa de integración

Para obtener los datos del cliente, el sistema pasa por una **capa de integración** que tiene un API Gateway y consume los servicios necesarios. Inicialmente cuenta con 3 servicios principales:

1. Consulta de datos básicos
2. Consulta de movimientos
3. Transferencias

Acá sos libre de agregar más servicios si ves que mejora el rendimiento o la calidad de la respuesta.

## Elementos normativos

Hay que mencionar aquellos elementos normativos que son importantes para entidades financieras: leyes de datos personales, seguridad, y todo lo que aplique.

## Requisitos transversales

Estos son los requisitos que atraviesan toda la arquitectura:

- Alta disponibilidad (HA)
- Tolerancia a fallos
- Recuperación ante desastres (DR)
- Seguridad y Monitoreo
- Excelencia operativa y auto-healing
- Infraestructura en nube (Azure o AWS) con baja latencia
- Arquitectura desacoplada, reutilizable y cohesionada

## Modelo C4

El modelo tiene que seguir el **modelo C4**:

1. Modelo de Contexto
2. Modelo de aplicación o contenedor
3. Modelo de componentes

La infraestructura se puede modelar como se considere usando la herramienta de preferencia.
