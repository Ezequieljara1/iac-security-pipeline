# DevSecOps IaC Pipeline

![Pipeline](https://github.com/Ezequieljara1/iac-security-pipeline/actions/workflows/devsecops-pipeline.yml/badge.svg)

**ES** · Pipeline de seguridad para infraestructura como código en Azure (Bicep). Incluye una plantilla **insegura a propósito**, su versión **corregida**, y un pipeline que (1) exige que la corregida pase Checkov y (2) comprueba que el escáner **sigue detectando** los problemas de la insegura. Demuestra que el control realmente bloquea errores, y no solo que "está en verde".

**EN** · A security pipeline for Azure IaC (Bicep). It ships an intentionally **insecure** template, its **fixed** version, and a pipeline that (1) requires the fixed one to pass Checkov and (2) verifies the scanner **still detects** the insecure one's flaws.

> ⚠️ `examples/insecure/main.bicep` es solo una demostración de detección. **No la despliegues.**

## Cómo funciona

```mermaid
flowchart LR
    A[Push / Pull Request] --> B[Compilar Bicep a ARM]
    B --> C{Plantilla corregida}
    B --> D{Plantilla insegura}
    C -->|Checkov| E[Debe PASAR<br/>excepciones justificadas]
    D -->|Checkov| F[Debe DETECTAR<br/>los 11 checks esperados]
    E --> G[Merge permitido]
    F --> G
    A --> H[Gitleaks: secretos]
```

| Job | Qué garantiza |
|---|---|
| **Gate: plantilla corregida debe pasar** | Cualquier hallazgo nuevo no justificado pone el pipeline en rojo |
| **Prueba de detección** | Si el escáner pierde cobertura (p. ej. tras actualizar Checkov), falla; es un test de regresión del control |
| **Gitleaks** | Ningún secreto llega al repositorio |

## Resultado (Checkov 3.4.15)

| Plantilla | Pasados | Fallidos |
|---|---|---|
| `examples/insecure` | 22 | 12 |
| `examples/secure` | 32 | 0 (con 2 excepciones justificadas) |

Tabla completa de hallazgo → causa → corrección: [docs/before-after.md](docs/before-after.md).
Excepciones aceptadas: [docs/checkov-exceptions.md](docs/checkov-exceptions.md).

## Probarlo en tu equipo
Requiere Azure CLI con Bicep y Python 3.9 o superior. **No necesita suscripción de Azure.**

Linux / macOS / Git Bash:
```bash
pip install checkov
mkdir -p build/insecure build/secure
az bicep build --file examples/insecure/main.bicep --outfile build/insecure/main.json
az bicep build --file examples/secure/main.bicep --outfile build/secure/main.json
checkov -d build/insecure --framework arm
checkov -d build/secure --framework arm --skip-check CKV_AZURE_59,CKV_AZURE_189
```

PowerShell (se usa `python -m checkov.main` porque con `pip install` en modo usuario el comando `checkov` suele quedar fuera del PATH):
```powershell
pip install checkov
New-Item -ItemType Directory -Force build\insecure, build\secure | Out-Null
az bicep build --file examples/insecure/main.bicep --outfile build/insecure/main.json
az bicep build --file examples/secure/main.bicep --outfile build/secure/main.json
python -m checkov.main -d build/insecure --framework arm
python -m checkov.main -d build/secure --framework arm --skip-check CKV_AZURE_59,CKV_AZURE_189
```

Verificar la prueba de detección:

```bash
checkov -d build/insecure --framework arm -o json > checkov-insecure.json
python scripts/assert_findings.py checkov-insecure.json examples/insecure/expected_findings.txt
```

```powershell
python -m checkov.main -d build/insecure --framework arm -o json 2>$null | Out-File -Encoding utf8 checkov-insecure.json
python scripts/assert_findings.py checkov-insecure.json examples/insecure/expected_findings.txt
```

## Ver el pipeline bloquear un cambio (demo en 3 minutos)
1. `git checkout -b demo/regresion-insegura`
2. En `examples/secure/main.bicep`, cambia `minimumTlsVersion: 'TLS1_2'` a `'TLS1_0'`.
3. Haz commit, sube la rama y abre un Pull Request hacia `main`.
4. El job **Gate** fallará en rojo con `CKV_AZURE_44`. Esa captura es la evidencia de que el control bloquea.
5. Cierra el PR sin fusionar y borra la rama.

Para que el bloqueo sea obligatorio: *Settings → Rules → Rulesets* y exige que los checks pasen antes de fusionar.

## Límites conocidos
- Checkov, en esta ejecución, no evaluó `allowBlobPublicAccess` ni `allowSharedKeyAccess`. Los cubre [cloud-misconfig-auditor](https://github.com/Ezequieljara1/cloud-misconfig-auditor). Detalle en [docs/before-after.md](docs/before-after.md).
- El escaneo es estático: no sustituye a Defender for Cloud ni a Azure Policy sobre recursos desplegados.
- Probado con Checkov 3.4.15 y Bicep 0.49.2; los IDs de checks pueden cambiar entre versiones, por eso la versión está fijada en el workflow.

## Hoja de ruta
- [ ] Salida SARIF hacia GitHub Code Scanning
- [ ] Módulo con Private Endpoint para eliminar las 2 excepciones
- [ ] Regla de protección de rama que exija el pipeline
- [ ] Equivalente para Terraform

## Autor
**Exequiel Neptali Quispe Jara** · Cloud Security · Arequipa, Perú