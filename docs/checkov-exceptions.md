# Excepciones de Checkov (justificadas)

Aplican solo a `examples/secure` y se pasan al pipeline con `--skip-check` (variable `ACCEPTED_CHECKS`).

| Check | Estado | Justificación | Plan |
|---|---|---|---|
| CKV_AZURE_59 | Aceptado | Storage con firewall en `Deny`, HTTPS, TLS 1.2 y sin clave compartida. Deshabilitar por completo el acceso de red público requiere Private Endpoint (costo). | Módulo opcional con Private Endpoint |
| CKV_AZURE_189 | Aceptado | Key Vault con firewall en `Deny` y RBAC. Mismo motivo: requiere Private Endpoint. | Idem |

Regla del repo: una excepción nueva exige una fila en esta tabla y una revisión en el PR.
