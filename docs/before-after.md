# Antes y después

Resultado real de Checkov 3.4.15 (framework ARM, plantillas Bicep compiladas):

| Plantilla | Checks pasados | Checks fallidos |
|---|---|---|
| `examples/insecure` | 22 | 12 |
| `examples/secure` (con 2 excepciones justificadas) | 32 | 0 |

## Hallazgo → causa → corrección

| Check | Qué detecta | Causa en `insecure` | Corrección en `secure` |
|---|---|---|---|
| CKV_AZURE_10 | SSH abierto a Internet | `sourceAddressPrefix: '*'` en puerto 22 | Origen = IP /32 de administración |
| CKV_AZURE_9 | RDP abierto a Internet | `sourceAddressPrefix: '*'` en puerto 3389 | Regla eliminada |
| CKV_AZURE_3 | HTTPS no obligatorio | `supportsHttpsTrafficOnly: false` | `true` |
| CKV_AZURE_44 | TLS obsoleto | `minimumTlsVersion: 'TLS1_0'` | `'TLS1_2'` |
| CKV_AZURE_35 | Firewall de Storage abierto | `networkAcls.defaultAction: 'Allow'` | `'Deny'` |
| CKV_AZURE_206 | Sin replicación | `Standard_LRS` | `Standard_GRS` |
| CKV_AZURE_42 | Key Vault no recuperable | Soft delete no habilitado | `enableSoftDelete: true` |
| CKV_AZURE_110 | Sin purge protection | `enablePurgeProtection: false` | `true` |
| CKV_AZURE_109 | Firewall de Key Vault abierto | `networkAcls.defaultAction: 'Allow'` | `'Deny'` |
| CKV_AZURE_59 | Storage con acceso de red público | `publicNetworkAccess: 'Enabled'` | **Excepción aceptada** (ver abajo) |
| CKV_AZURE_189 | Key Vault con acceso de red público | `publicNetworkAccess: 'Enabled'` | **Excepción aceptada** (ver abajo) |
| CKV_AZURE_43 | Nombre de Storage | El nombre usa una expresión que el escáner no resuelve | Nombre por parámetro con valor por defecto |

## Excepciones aceptadas

Ver [checkov-exceptions.md](checkov-exceptions.md).

## Qué NO detectó este escaneo (límite honesto)

En esta ejecución, Checkov no evaluó dos configuraciones inseguras que sí sembré en `insecure`:
`allowBlobPublicAccess: true` y `allowSharedKeyAccess: true`. Ninguno de los 34 checks ejecutados las cubre.
Esas dos las detecta el proyecto hermano
[cloud-misconfig-auditor](https://github.com/Ezequieljara1/cloud-misconfig-auditor) (reglas STG-001 y STG-005),
que trabaja sobre la configuración exportada. Dos herramientas, dos ángulos: **ninguna cubre todo**.
