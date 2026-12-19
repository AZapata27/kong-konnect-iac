terraform {
  required_version = ">= 1.6"

  required_providers {
    # Provider oficial de Kong para la plataforma Konnect.
    konnect = {
      source  = "kong/konnect"
      version = "3.32.0"
    }
  }

  # State remoto en HCP Terraform (free tier). La organización llega por la variable de
  # entorno TF_CLOUD_ORGANIZATION y el token por TF_TOKEN_app_terraform_io (ver README).
  # El workspace debe estar en "Execution mode: Local": el plan/apply corre en GitHub Actions
  # (o en tu equipo) y HCP Terraform solo guarda y bloquea el state.
  cloud {
    workspaces {
      name = "konnect-assist"
    }
  }
}

# El token NO va aquí: el provider lo lee de la variable de entorno KONNECT_TOKEN
# (en el pipeline viene del secret KONNECT_TOKEN).
provider "konnect" {
  server_url = "https://${var.konnect_region}.api.konghq.com"
}
