# Diagrama C4 de Contexto

> **Audiencia:** No técnica (gerencia, negocio, stakeholders, QA manual)
> **Archivo:** `diagrams/01-c4-contexto.drawio`
> **Nivel de detalle:** Alto nivel, sin componentes internos

![Diagrama C4 de Contexto — Banca por Internet BP](imagenes/01-c4-contexto.drawio.svg)

---

## ¿Qué es este diagrama y por qué lo tenemos?

Imaginate que alguien te pregunta "¿de qué trata el sistema de Banca por Internet?" y solo tenés un minuto para explicarle. Este diagrama es exactamente eso: una foto de alto nivel que muestra **qué es el sistema, quién lo usa y con qué otros sistemas se conecta**.

Tratamos al sistema como una **caja negra**. No nos importa si usa React o COBOL, si tiene una base de datos o diez. Solo importa: ¿quién lo usa? ¿Con qué se comunica? Es como mirar un mapa de Google desde el satélito: ves las ciudades y las rutas, pero no las calles.

Este nivel de abstracción es perfecto para gerencia y negocio porque no necesitan saber de tecnología. Necesitan entender **qué hace el sistema y qué dependencias tiene**.

---

## Cómo leerlo

El diagrama es bastante intuitivo, pero por si acaso:

1. **El rectángulo azul grande en el centro** es el sistema de Banca por Internet BP. Es el protagonista.

2. **El rectángulo amarillo abajo** es el Cliente BP. Es la única persona que interactúa directamente con el sistema.

3. **Los rectángulos grises alrededor** son los sistemas externos. Son como "vecinos" con los que Banca necesita hablar para funcionar.

Las **líneas continuas** significan que hay una interacción directa (el cliente abre la app). Las **líneas punteadas** significan que Banca se conecta con sistemas de terceros para hacer su trabajo.

---

## ¿Qué puede hacer el cliente con este sistema?

Básicamente, Banca por Internet le permite al cliente hacer desde su casa lo que antes tenía que ir a una sucursal a hacer:

- **Ver sus movimientos** — cuánto tiene, en qué gastó, cuándo le depositaron
- **Transferir dinero** — a sus propias cuentas o a cuentas de otros bancos
- **Pagar servicios** — luz, agua, teléfono, internet
- **Administrar beneficiarios** — agregar o quitar las cuentas a las que le puede enviar plata
- **Recibir alertas** — un email o un push cuando pasa algo con su cuenta

---

## ¿Quién usa el sistema?

El usuario es una **persona natural** (no empresas). Puede entrar de dos formas:

| Canal | Qué es | Ejemplo cotidiano |
|---|---|---|
| **Web** | Abre el navegador en su computador y entra a la banca | Transferir plata desde la oficina |
| **Móvil** | Abre la app en el celular, con Face ID o huella | Pagar la luz mientras espera el colectivo |

Los dos canales hablan con el mismo backend, pero la experiencia es distinta. En el celular todo es más rápido y con menos pasos; en la web podés ver tablas más grandes y hacer cosas más complejas.

---

## ¿Con quién habla el sistema?

Acá es donde se pone interesante. Banca por Internet no vive sola en el universo. Necesita conectarse con un montón de sistemas externos para poder funcionar. Agrupémoslos por tipo:

### Los que manejan la plata

| Sistema | Qué hace | Cuándo lo necesitás |
|---|---|---|
| **Core Bancario** | Es el "cerebro" que tiene todas las cuentas, saldos y movimientos | Siempre. Cada consulta, cada transferencia, todo pasa por acá |
| **Sistema Complementario** | Datos extra del cliente que no están en el Core | Cuando mirás tu perfil o te estás registrando |
| **Red Interbancaria** | La autopista que conecta bancos entre sí | Cuando le mandás plata a alguien de otro banco |

### Los que verifican tu identidad

| Sistema | Qué hace | Cuándo lo necesitás |
|---|---|---|
| **Proveedor de Identidad** | Confirma que sos vos (OAuth 2.0) | Cuando te logueás o autorizás una transferencia grande |
| **Registro Civil** | Valida tu cédula o documento oficial | Cuando te registrás por primera vez |
| **Proveedor Biométrico** | Compara tu cara con la foto del documento | También en el registro — para confirmar que no sos un bot |

### Los que te avisan

| Sistema | Qué hace | Cuándo lo necesitás |
|---|---|---|
| **Correo (SES)** | Manda emails con comprobantes y alertas | Después de cada transferencia, o si hay un intento sospechoso |
| **Push (FCM)** | Manda notificaciones al celular | Alertas en tiempo real — "te depositaron", "alguien intentó entrar" |

### Los demás

| Sistema | Qué hace | Cuándo lo necesitás |
|---|---|---|
| **Servicios Básicos** | Las empresas de luz, agua, etc. | Cuando pagás una factura |
| **SIEM** | Un sistema que vigila la seguridad 24/7 | Todo el tiempo, pero en segundo plano — nunca te molesta |

---

## ¿Cómo se conectan todo?

Si dibujamos un esquema rápido:

```
                         ┌─────────────────┐
                         │  Core Bancario  │
                         └────────┬────────┘
                                  │
┌──────────────┐    ┌─────────────▼─────────────┐    ┌──────────────────┐
│  Registro    │◄───│                             │───►│  Proveedor      │
│  Civil       │    │                             │    │  Identidad       │
└──────────────┘    │                             │    └──────────────────┘
                    │   BANCA POR INTERNET BP     │
┌──────────────┐    │         (sistema)           │    ┌──────────────────┐
│  Proveedor   │◄───│                             │───►│  Red             │
│  Biométrico  │    │                             │    │  Interbancaria   │
└──────────────┘    └─────────────▲─────────────┘    └──────────────────┘
                                  │
┌──────────────┐    ┌─────────────┴─────────────┐    ┌──────────────────┐
│  Correo      │◄───│                             │───►│  Servicios       │
│  (SES)       │    │                             │    │  Básicos         │
└──────────────┘    │         Cliente BP          │    └──────────────────┘
                    └─────────────────────────────┘
┌──────────────┐
│  Push (FCM)  │
└──────────────┘
```

El cliente está abajo, el sistema en el centro, y todo lo demás alrededor. Todo entra y sale del cuadro azul.

---

## Las conversaciones entre sistemas

Cada línea del diagrama es en realidad una **conversación**. Algunas son rápidas (como una llamada), otras son como mandar una carta (no esperás respuesta):

| Conexión | Tipo | Qué pasa |
|---|---|---|
| Cliente → Banca | Síncrona | Abrís la app y te muestra tus cuentas al toque |
| Banca → Core | Síncrona | Banca le pregunta al Core "¿cuánto tiene este tipo?" y el Core responde |
| Banca → Proveedor Identidad | Síncrona | "¿Este usuario es legítimo?" — respuesta sí o no |
| Banca → Interbancaria | Síncrona | "Mandale plata a este banco" — y esperás confirmación |
| Banca → Correo | Asíncrona | Le manda el email y listo, no espera que lo leas |
| Banca → Push | Asíncrona | Manda la notificación y sigue con su vida |
| Banca → SIEM | Asíncrona | Le cuenta qué pasó, pero no le importa si el SIEM está dormido |

La diferencia clave: **síncrono** = esperás respuesta (como una llamada telefónica). **Asíncrono** = mandás el mensaje y seguid adelante (como mandar un WhatsApp a las 3am).

---

## Algo que hay que tener en cuenta

- **El Core es vital.** Si el Core se cae, la banca no funciona. Por eso tiene protección: guarda datos en caché (para no depender 100% del Core) y tiene un "circuit breaker" que básicamente dice "si el Core me está fallando mucho, dejó de molestarlo un rato y uso lo que tengo guardado".

- **Las notificaciones no son urgentes para el sistema.** Si el servicio de emails se cae, la transferencia igual se procesa. Los emails se mandan después, cuando todo vaya bien. Nadie murió porque le llegue el comprobante 5 minutos tarde.

- **El SIEM es como un cámara de seguridad.** Está grabando todo, pero si se apaga, vos igual podés entrar y salir de tu casa. No bloquea nada.

- **Ningún sistema externo es "nuestro".** No controlamos el Core, ni al proveedor biométrico, ni a la red interbancaria. Si alguno falla, el sistema tiene que saber manejarlo sin que el cliente se entere (o al menos, sin que le explote todo).
