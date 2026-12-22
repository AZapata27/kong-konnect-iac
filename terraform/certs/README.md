# Certificados públicos de los data planes

Un archivo por control plane: `<nombre-del-control-plane>.crt` (por ejemplo `canary-release-demo.crt`).

- Solo el **certificado público** (`-----BEGIN CERTIFICATE-----`). No es secreto.
- La **llave privada** se queda en la máquina del data plane (carpeta `certs/` del repo de la demo, ignorada por git).
- Si el archivo no existe, Terraform crea el control plane igual y pinea el certificado cuando lo agregues.

Para generarlo, en el repo de la demo: `.\scripts\new-dp-cert.ps1` y copia `certs\tls.crt` aquí con el nombre del control plane.
