# DevSecOps

## Pipeline de CI/CD

```
┌─────────────────────────────────────────────────────────────┐
│                      PIPELINE CI/CD                         │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  1. Lint                →  8. SBOM (Software Bill of Materials) │
│  2. Pruebas unitarias   →  9. Firma de imagen              │
│  3. SAST                → 10. Pruebas de integración       │
│  4. SCA                 → 11. DAST                         │
│  5. Secretos            → 12. Quality gate                  │
│  6. IaC scan            → 13. Publicación a ECR            │
│  7. Container scan      → 14. Despliegue (GitOps)          │
│                          → 15. Validación post-deploy       │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

## Herramientas por fase

| Fase | Herramienta | Descripción |
|---|---|---|
| Lint | ESLint, golangci-lint | Análisis de estilo de código |
| Pruebas unitarias | Jest, JUnit, pytest | Cobertura mínima 80% |
| SAST | SonarQube, Semgrep | Análisis de código estático |
| SCA | Snyk, Dependabot | Vulnerabilidades en dependencias |
| Secretos | GitLeaks, truffleHog | Detección de secretos en código |
| IaC scan | tfsec, Checkov | Validación de Terraform |
| Container scan | Trivy, ECR scan | Vulnerabilidades en imágenes |
| SBOM | Syft | Inventario de componentes |
| Firma | Cosign | Firma de imágenes OCI |
| Integración | Postman, pytest | Tests de API |
| DAST | OWASP ZAP | Pruebas de seguridad dinámicas |
| Quality gate | SonarQube | Umbral de calidad mínimo |
| Publicación | ECR | Registro de imágenes |
| Despliegue | Argo CD | GitOps |
| Post-deploy | Health checks, smoke tests | Validación de integridad |

## Shift-left

La idea del shift-left es que la seguridad y la calidad no son algo que se revisa al final, sino que se van controlando desde la primera línea de código. Cuanto antes detectás un problema, menos cuesta arreglarlo.

| Etapa | Acción |
|---|---|
| IDE | Extensions de linting y SAST |
| Pre-commit | GitLeaks, linting |
| Pre-push | Unit tests, lint |
| CI | Pipeline completo |
| Registro | Container scan, SBOM |

## Gestión de secretos

| Qué | Dónde | Nunca |
|---|---|---|
| API keys | AWS Secrets Manager | .env en Git |
| Contraseñas | AWS Secrets Manager | Código fuente |
| Certificados | AWS Certificate Manager | Archivos planos |
| Tokens | AWS Secrets Manager + KMS | Logs |
| Variables de configuración no sensible | .env (referencias) | Valores reales en .env |

### Rotación

| Secret | Frecuencia | Método |
|---|---|---|
| Database passwords | 90 días | Automática con Secrets Manager |
| API keys | Según proveedor | Automática o manual |
| Certificados TLS | Antes de expiración | ACM automático |
| JWT signing keys | 30 días | Automática |

## Promoción de ambientes

La idea acá es simple: cada ambiente tiene sus propias reglas de quién puede desplegar y cuántas aprobaciones se necesitan. No es lo mismo un push a dev que llevar algo a producción.

| Ambiente | Despliegue | Aprobación |
|---|---|---|
| Development | Automático | Ninguna (push a main) |
| QA | Automático | Ninguna (post-merge) |
| Staging | Manual | 1 aprobación |
| Certification | Manual | 2 aprobaciones |
| Production | Manual | 2 aprobaciones + window |

### Separación de funciones

| Rol | Ambientes | Acciones |
|---|---|---|
| Developer | Dev, QA | Push, merge |
| Tech Lead | Staging | Aprobar despliegue |
| Architect | Certification | Aprobar cambios arquitectónicos |
| SRE | Production | Aprobar y ejecutar despliegue |

## GitOps con Argo CD

```
Git (repo infra) → Argo CD → Detecta cambio → Sync automático → Kubernetes
```

### Canary deployments

1. Desplegar nueva versión al 5% del tráfico
2. Monitorear métricas por 15 minutos
3. Si métricas OK → escalar al 100%
4. Si métricas fallan → rollback automático

### Rollback

- Automático si health check falla
- Manual desde consola Argo CD
- Basado en Git: revertir commit y push
