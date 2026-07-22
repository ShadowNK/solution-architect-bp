# Onboarding y KYC

## Descripción

El sistema de onboarding es el que permite que nuevos usuarios se registren. Para eso, verificamos su identidad a través de documentos, reconocimiento facial y validación contra fuentes externas. Todo está pensado para cumplir con los requisitos AML/KYC y al mismo tiempo proteger la privacidad del usuario.

## Flujo de onboarding

Acá te muestro el flujo completo paso a paso:

| # | Paso | Componente | Descripción |
|---|---|---|---|
| 1 | Consentimiento | App | Usuario acepta términos y condiciones, política de datos |
| 2 | Captura de documento | App | Foto de cédula/identificación oficial |
| 3 | Validación documental | svc_kyc → Registro Civil | OCR + verificación contra Registro Civil |
| 4 | Validación de datos | svc_kyc | Cruce de información documento vs. Registro |
| 5 | Captura de selfie | App | Foto del rostro del usuario |
| 6 | Liveness activa | svc_facial | Detección de vida real (no foto/video) |
| 7 | Comparación facial | svc_facial | Matching selfie vs. documento |
| 8 | Anti-spoofing / deepfake | svc_facial | Detección de fraude biométrico |
| 9 | AML / listas restrictivas | svc_kyc | Verificación contra listas PEP/sanciones |
| 10 | Creación o vinculación | svc_kyc | Crea cliente nuevo o vincula existente |
| 11 | Registro de dispositivo | svc_sesiones | Registra dispositivo biométrico |
| 12 | Configuración de credenciales | svc_idp | Usuario + contraseña + factores |
| 13 | Activación | svc_idp | Activa cuenta para acceso normal |

## Proveedores evaluados

Para el KYC y la parte biométrica, evaluamos dos opciones principales:

### Opción 1: AWS

| Servicio | Función |
|---|---|
| Amazon Rekognition | Reconocimiento facial, liveness, comparación |
| Amazon Textract | OCR de documentos |
| Amazon Comprehend | Análisis de texto (AML) |

**Ventajas:**
1. Integración nativa con otros servicios AWS
2. Escalabilidad gestionada
3. Costo por uso

### Opción 2: Azure

| Servicio | Función |
|---|---|
| Azure Face API | Reconocimiento facial, liveness |
| Azure Computer Vision | OCR de documentos |
| Azure Cognitive Services | Análisis de texto |

**Ventajas:**
1. Modelo de liveness más maduro
2. Certificaciones financieras

### Selección recomendada

La recomendación es ir con **AWS** por la integración con la infraestructura existente y el costo. Eso sí, tenés que validar estos puntos antes de cerrar:

- Precisión del liveness detection
- Residencia de datos (regulación)
- Costo por verificación
- Contratos y SLA

## Consideraciones de privacidad biométrica

En cuanto a la privacidad de los datos biométricos, acá no hay espacio para improvisar. Te dejo los principios que seguimos:

| Principio | Implementación |
|---|---|
| No conservar imágenes | Eliminar después de procesar |
| No conservar plantillas | Solo mantener resultado (match/no-match) |
| Evidencia mínima | Mantener hash del resultado, timestamp, score |
| Consentimiento explícito | Términos claros antes de captura |
| Retención mínima | Política de eliminación automática |
| Revisión manual excepcional | Solo bajo sospecha de fraude |
| RBAC y auditoría | Acceso restringido, toda acción registrada |

## Post-onboarding

Una vez que el usuario completó el onboarding, puede acceder al sistema de dos formas:

| Método | Descripción |
|---|---|
| Usuario y contraseña | Credenciales configuradas en paso 12 |
| Biometría local | Huella o rostro (desbloquea material protegido en Keychain/Keystore) |

**Nota:** La biometría desbloquea material protegido localmente. Para operaciones de riesgo, el servidor solicita step-up adicional. O sea, la biometría es cómoda para el día a día, pero si querés hacer algo delicado, te vamos a pedir más.

## Controles de seguridad

| Control | Descripción |
|---|---|
| Device binding | Dispositivo registrado asociado al usuario |
| Root/jailbreak detection | Bloquea dispositivos comprometidos |
| Pinning con rotación | Certificate pinning para APIs |
| Attestation | Verifica integridad del dispositivo |
| Bloqueo por versión | Versión mínima de la app |
| Caché local cifrada | Datos mínimos, cifrados |
