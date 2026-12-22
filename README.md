# kong-konnect-iac

Infraestructura como código de la **plataforma Kong Konnect** (org *Assist Consultores*, región `us`) para las demos de Kong. Aquí viven los recursos de plataforma; la configuración de cada gateway vive en el repo de su demo.

| Capa | Qué es | Dónde |
|---|---|---|
| 1. Plataforma Konnect | Control planes híbridos, certificados de data plane | **Este repo** (Terraform, provider `kong/konnect`) |
| 2. Runtime del data plane | El contenedor de Kong que procesa el tráfico | Repo de la demo (`docker-compose.yml`) |
| 3. Configuración del gateway | Services, Routes, Upstreams, Targets, plugins | Repo de la demo (decK + GitHub Actions) |

Demos gestionadas hoy:

| Control plane | Repo de la demo |
|---|---|
| `canary-release-demo` | [kong-canary-release-demo](https://github.com/AZapata27/kong-canary-release-demo) |
| `mcp-demo` | [kong-mcp-demo](https://github.com/AZapata27/kong-mcp-demo) |

## Conceptos

- **Control plane híbrido (`CLUSTER_TYPE_CONTROL_PLANE`)**: Konnect guarda la configuración y la empuja a los data planes. No procesa tráfico. Tú no operas base de datos ni Admin API.
- **Data plane**: el Kong que procesa el tráfico, en la red que quieras (Docker local, K8s, OpenShift, nube del cliente). Solo la telemetría sale hacia Konnect.
- **`pinned_client_certs`**: el control plane solo acepta data planes cuyo certificado esté registrado ("pineado"). Por eso aquí se versiona el **certificado público** de cada data plane; la **llave privada** se queda en la máquina del data plane y nunca entra a este repo ni al state.
- **State**: la memoria de Terraform (qué recurso de Konnect corresponde a qué bloque de código). Vive en **HCP Terraform** (free tier) para que el pipeline pueda actualizar y destruir lo que creó.
- **Lock file (`terraform/.terraform.lock.hcl`)**: fija la versión exacta del provider y sus hashes, para que tu equipo y el pipeline usen el mismo binario. Lo genera Terraform; no se edita a mano.

## Pipeline

`.github/workflows/terraform.yml`

- **Pull request**: `fmt`, `validate` y `plan`. No cambia nada; el plan queda en el resumen del job.
- **Merge a la rama por defecto**: `plan` + `apply` en el environment `konnect-assist`. El resumen del job muestra los valores para el `.env` del data plane.

## Configuración (una sola vez)

1. **HCP Terraform** (https://app.terraform.io): crea una cuenta y una organización (por ejemplo `kong-poc`).
   - Organization settings > General > **Default execution mode: Local**. Así el plan/apply corre en GitHub Actions y HCP solo guarda y bloquea el state. El workspace `konnect-assist` se crea solo en el primer `terraform init`.
   - User settings > Tokens > **Create an API token**.
2. **GitHub** (este repo) > Settings > Secrets and variables > Actions:
   - Secret `KONNECT_TOKEN`: token de Konnect (PAT `kpat_…` o, mejor, System Account `spat_…` si tienes rol de organization-admin).
   - Secret `TF_API_TOKEN`: el token de HCP Terraform.
   - Variable `TF_CLOUD_ORGANIZATION`: el nombre de la organización de HCP Terraform.
3. Opcional: Settings > Environments > `konnect-assist` > **Required reviewers** para aprobar cada apply.
4. Actions > terraform-konnect > **Run workflow**. Crea el control plane `canary-release-demo`.

## Conectar el data plane de una demo

1. En el repo de la demo genera la llave y el certificado (la llave no sale de tu equipo): `.\scripts\new-dp-cert.ps1`.
2. Copia **solo** `certs\tls.crt` a `terraform/certs/<control-plane>.crt` de este repo (por ejemplo `canary-release-demo.crt`) y ábrelo en un PR. El plan muestra el certificado que se va a pinear; el merge lo aplica.
3. Copia al `.env` de la demo los valores que publica el job de apply y levanta el data plane con `docker compose up -d`.

## Agregar otra demo

Añade una entrada a `control_planes` en `terraform/variables.tf` (por ejemplo `ai-gateway-demo`) y, cuando tengas su data plane, su certificado en `terraform/certs/`.

## Correrlo desde tu equipo (opcional)

```powershell
$s = Read-Host "Token de Konnect" -AsSecureString
$env:KONNECT_TOKEN = [Net.NetworkCredential]::new("", $s).Password
$env:TF_CLOUD_ORGANIZATION = "kong-poc"
terraform login        # una vez: guarda el token de HCP Terraform
cd terraform; terraform init; terraform plan
```

Si un control plane ya existe en Konnect (creado a mano o con un script), impórtalo antes del apply: `terraform import 'konnect_gateway_control_plane.this["canary-release-demo"]' <id>`.

## Cambiar la versión del provider

Edita `version` en `terraform/versions.tf` y regenera el lock para Windows y para Linux (el pipeline):

```powershell
cd terraform
terraform init -upgrade
terraform providers lock -platform=windows_amd64 -platform=linux_amd64
```

Sube los dos archivos en el mismo PR.

## Limpieza

`terraform destroy` (local) borra los control planes y todo lo que decK puso en ellos.

## Seguridad

- Ningún secreto en el repo ni en el state: el token de Konnect va en GitHub Secrets y las llaves privadas se quedan en cada data plane.
- Para clientes: System Accounts con permisos mínimos, aprobación manual en el environment y un state por cliente/ambiente.

> Revisa y valida este código antes de usarlo con un cliente.
