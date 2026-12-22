output "control_planes" {
  description = "IDs y endpoints que necesita el data plane (.env del repo de la demo). No son secretos."
  value = {
    for name, cp in konnect_gateway_control_plane.this : name => {
      id                     = cp.id
      control_plane_endpoint = replace(cp.config.control_plane_endpoint, "/^https?:///", "")
      telemetry_endpoint     = replace(cp.config.telemetry_endpoint, "/^https?:///", "")
      certificate_pinned     = contains(keys(local.dp_certs), name)
    }
  }
}
