# Seguridad

## Modelo de seguridad

**Zero Trust:** No nos fiamos de ningún componente por defecto, ni de los internos ni de los externos. Si no está autenticado, no entra. Así de simple.

## Principios

1. **Mínimo privilegio:** Cada servicio, usuario y componente solo tiene el acceso necesario
2. **Segregación de funciones:** Nadie tiene acceso total
3. **Defensa en profundidad:** Múltiples capas de seguridad
4. **Seguridad por diseño:** Integrada desde el inicio, no como adición

## Controles por capa

### Capa de red

| Control | Implementación |
|---|---|
| TLS | En tránsito para toda comunicación |
| mTLS | Entre servicios críticos (futuro: service mesh) |
| WAF | CloudFront WAF con reglas OWASP |
| Rate limiting | API Gateway + ALB |
| DDoS protection | CloudFront + AWS Shield |
| Private subnets | Todos los microservicios en subredes privadas |
| Network segmentation | Por zona de confianza (pública, DMZ, privada) |

### Capa de aplicación

| Control | Implementación |
|---|---|
| OAuth 2.0 / OIDC | Autenticación estándar |
| PKCE | Protección contra interpelación |
| RBAC / ABAC | Control de acceso por rol y atributos |
| Input validation | Validación en cada capa |
| Output encoding | Protección XSS |
| CSP | Content Security Policy en SPA |
| CORS | Configuración restrictiva |

### Capa de datos

| Control | Implementación |
|---|---|
| Cifrado en reposo | KMS para Aurora, S3, ElastiCache |
| Cifrado en tránsito | TLS 1.2+ |
| Enmascaramiento | Datos sensibles en logs y auditoría |
| Minimización | Solo datos necesarios |
| Rotación de claves | Automática con KMS |
| Secrets Manager | Contraseñas, tokens, certificados |

### Capa de infraestructura

| Control | Implementación |
|---|---|
| Hardening | AMIs hardened, Pod Security Standards |
| IAM Roles for Service Accounts | Permisos granulares por servicio |
| Network Policies | Restricción de tráfico entre pods |
| Vulnerability scanning | GuardDuty, ECR scan |
| Container scanning | En pipeline CI/CD |
| IaC scanning | Terraform plan + tfsec |

## Amenazas y mitigaciones

| Amenaza | Mitigación |
|---|---|
| Robo de token | BFF, secure storage, rotación, detección de reutilización |
| Session hijacking | HttpOnly cookies, SameSite, device binding |
| SQL injection | Prepared statements, ORM, input validation |
| XSS | CSP, output encoding, sanitización |
| CSRF | SameSite cookies, tokens CSRF |
| DDoS | WAF, CloudFront, rate limiting, Shield |
| Man-in-the-middle | TLS 1.2+, certificate pinning |
| Credential stuffing | Rate limiting, CAPTCHA, bloqueo temporal |
| Insider threat | RBAC, auditoría, segregación de funciones |
| Supply chain | SCA, SBOM, dependency scanning |

## Threat Modeling

El threat modeling lo hacemos para los flujos críticos del sistema, así que nos vamos a enfocar en los que realmente importan:

1. Autenticación y autorización
2. Transferencias
3. Onboarding/KYC
4. Integración con Core
5. Integración interbancaria

### STRIDE por flujo

| Flujo | Spoofing | Tampering | Repudiation | Info Disclosure | DoS | Elevation |
|---|---|---|---|---|---|---|
| Auth | Alto | Medio | Bajo | Alto | Medio | Bajo |
| Transfer | Alto | Alto | Bajo | Alto | Alto | Bajo |
| KYC | Medio | Medio | Bajo | Alto | Bajo | Bajo |
| Core | Medio | Alto | Bajo | Alto | Alto | Bajo |

## Gestión de vulnerabilidades

| Fase | Herramienta | Acción |
|---|---|---|
| Desarrollo | SAST (SonarQube) | Análisis estático en IDE y CI |
| Dependencias | SCA (Snyk/Dependabot) | Alertas de vulnerabilidades |
| Infraestructura | IaC scan (tfsec) | Validación de Terraform |
| Contenedores | ECR scan | Escaneo de imágenes |
| Runtime | GuardDuty | Detección de anomalías |
| Penetration testing | Anual | Pruebas externas |

## Estándares de seguridad

| Estándar | Aplicación |
|---|---|
| ISO 27001 | Gestión de seguridad de la información |
| NIST CSF | Framework de ciberseguridad |
| CIS Controls | Controles de seguridad prioritarios |
| OWASP ASVS | Estándares de verificación de seguridad de aplicaciones |
| OWASP MASVS | Estándares de seguridad de apps móviles |
| OWASP API Security Top 10 | Seguridad de APIs |
| OAuth 2.0 Security BCP | Mejores prácticas de OAuth |
| AML/KYC | Prevención de lavado de dinero |

## Backups inmutables

- Backups de Aurora con Object Lock en S3
- No eliminables durante período de retención
- Cifrados con KMS dedicado
- Acceso solo mediante proceso autorizado
