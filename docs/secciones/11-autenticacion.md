# Autenticación

## Estándar

Para la autenticación usamos **OAuth 2.0 / OpenID Connect** con el Identity Provider (IdP) que ya tiene la compañía. No reinventamos la rueda, usamos lo que ya está funcionando.

## Flujo recomendado: Authorization Code Flow + PKCE

### ¿Por qué PKCE?

Básicamente, PKCE es la forma segura de manejar la autenticación tanto en SPA como en móvil. Te explico por qué lo elegimos:

1. **Protección contra interpelación (authorization code interception):** PKCE genera un code_verifier que demuestra que quien canjea el código es quien inició el flujo.
2. **Seguro para SPA:** No almacena tokens en localStorage (usa cookies HttpOnly a través del BFF).
3. **Seguro para móvil:** Usa deep links con validación de aplicación.
4. **Recomendado por OAuth 2.0 Security BCP (RFC 9700).**

### ¿Por qué no Implicit Flow?

Te conviene saber por qué descartamos el Implicit Flow:

- Expone tokens en la URL
- No soporta refresh tokens
- Vulnerable a ataques de acceso por scripts maliciosos
- Deprecated en OAuth 2.1

### Flujo paso a paso

Acá te dejo el diagrama del flujo completo para que lo tengas de referencia:

```
┌─────────┐     ┌─────────┐     ┌─────────┐     ┌─────────┐
│  SPA /  │     │   BFF   │     │   IdP   │     │  API    │
│  App    │     │         │     │         │     │Gateway  │
└────┬────┘     └────┬────┘     └────┬────┘     └────┬────┘
     │               │               │               │
     │ 1. GET /auth  │               │               │
     │──────────────▶│               │               │
     │               │               │               │
     │ 2. code_challenge (PKCE)     │               │
     │──────────────────────────────▶│               │
     │               │               │               │
     │ 3. authorization_code        │               │
     │◀──────────────────────────────│               │
     │               │               │               │
     │ 4. code + code_verifier      │               │
     │──────────────▶│               │               │
     │               │               │               │
     │               │ 5. token request                │
     │               │──────────────▶│               │
     │               │               │               │
     │               │ 6. access_token + refresh_token│
     │               │◀──────────────│               │
     │               │               │               │
     │ 7. Cookie HttpOnly / Keychain│               │
     │◀──────────────│               │               │
     │               │               │               │
     │ 8. API request con Bearer    │               │
     │──────────────────────────────────────────────▶│
```

## Tokens

| Token | Duración | Uso | Almacenamiento |
|---|---|---|---|
| Access token | 5-10 minutos | Acceso a APIs | Cookie HttpOnly (web), Keychain/Keystore (móvil) |
| Refresh token | Rotativo, mayor duración | Renovación de access token | Cookie HttpOnly (web), Keychain/Keystore (móvil) |
| OTP/Challenge | 30-90 segundos | Autenticación de pasos sensibles | Memoria volátil |

### Almacenamiento seguro

Acá es donde tenés que ser muy cuidadoso. Te dejo la tabla de lo que sí y lo que no:

| Canal | Método | Nunca usar |
|---|---|---|
| Web | Cookie HttpOnly, Secure, SameSite (a través del BFF) | localStorage, sessionStorage |
| Móvil | iOS Keychain, Android Keystore | SQLite, SharedPreferences, DB local |

## MFA (Multi-Factor Authentication)

### Basado en riesgo

La idea es simple: cuanto más riesgo, más factores exigimos.

| Nivel de riesgo | Acción |
|---|---|
| Bajo | Solo credenciales |
| Medio | Credenciales + OTP o biometría |
| Alto | Credenciales + OTP + biometría |

### Factores disponibles

| Factor | Uso | Ejemplo |
|---|---|---|
| Contraseña | Factor principal | Login inicial |
| Biometría local | Factor secundario (post-onboarding) | Huella, rostro |
| OTP | Step-up para operaciones sensibles | Código de 6 dígitos |
| Push approval | Futuro | Aprobación desde另一aplicación |
| Passkeys | Futuro | FIDO2/WebAuthn |

## Rotación de Refresh Tokens

La rotación de refresh tokens es un tema que no podés ignorar. Te cuento cómo funciona:

- Cada uso de refresh token genera uno nuevo
- Si se detecta reutilización de un refresh token revocado, se revocan todos los tokens del usuario
- Asociación de sesión a dispositivo

## Duración de sesión

| Parámetro | Valor |
|---|---|
| Timeout por inactividad | 15 minutos |
| Duración absoluta | 8 horas |
| Reautenticación | Para operaciones de alto valor |

## Recomendaciones para el IdP

Estas son las configuraciones que te recomiendo implementar en el IdP:

1. Configurar el Authorization Code Flow + PKCE como flujo predeterminado
2. Habilitar refresh token rotation
3. Configurar detección de reutilización
4. Implementar revocación de tokens
5. Asociar sesiones a dispositivos
6. Soportar MFA basado en riesgo
