# Capa 1 de la arquitectura: la plataforma Konnect como código.
#   Capa 2 (runtime del data plane): docker-compose.yml en el repo de cada demo.
#   Capa 3 (config del gateway: services, routes, upstreams, plugins): decK en el repo de cada demo.

# Control plane híbrido: Konnect guarda la configuración y la empuja a los data planes,
# que corren donde quieras (Docker local, K8s, OpenShift, nube del cliente).
resource "konnect_gateway_control_plane" "this" {
  for_each = var.control_planes

  name         = each.key
  description  = each.value.description
  cluster_type = "CLUSTER_TYPE_CONTROL_PLANE" # híbrido
  auth_type    = "pinned_client_certs"        # solo entran data planes con un certificado registrado aquí
  labels       = merge(each.value.labels, { managed-by = "terraform" })
}

# Certificados públicos de los data planes, versionados en terraform/certs/<control-plane>.crt.
# La llave privada NUNCA está en este repo ni en el state: se genera en la máquina del data plane.
locals {
  dp_certs = {
    for name, _ in var.control_planes :
    name => file("${path.module}/certs/${name}.crt")
    if fileexists("${path.module}/certs/${name}.crt")
  }
}

# "Pinea" el certificado: el control plane solo acepta conexiones mTLS de ese data plane.
resource "konnect_gateway_data_plane_client_certificate" "this" {
  for_each = local.dp_certs

  control_plane_id = konnect_gateway_control_plane.this[each.key].id
  cert             = each.value
  title            = "${each.key}-dp"
}

# El control plane se llamaba "poc-canary". Estos bloques le dicen a Terraform que es el mismo recurso:
# lo renombra en su sitio en vez de destruirlo y crear otro (se perderían su ID, su endpoint y su config).
# Se pueden borrar después del primer apply.
moved {
  from = konnect_gateway_control_plane.this["poc-canary"]
  to   = konnect_gateway_control_plane.this["canary-release-demo"]
}

moved {
  from = konnect_gateway_data_plane_client_certificate.this["poc-canary"]
  to   = konnect_gateway_data_plane_client_certificate.this["canary-release-demo"]
}
