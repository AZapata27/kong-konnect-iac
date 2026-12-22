variable "konnect_region" {
  description = "Región del org de Konnect (Assist Consultores = us)."
  type        = string
  default     = "us"
}

variable "control_planes" {
  description = <<-EOT
    Control planes híbridos de las PoCs. La clave es el nombre en Konnect.
    Para agregar una PoC nueva basta con añadir una entrada (y su certificado en terraform/certs/<nombre>.crt).
  EOT
  type = map(object({
    description = string
    labels      = optional(map(string), {})
  }))
  default = {
    "poc-canary" = {
      description = "Demo canary release con decK (repo kong-canary-release-demo)"
      labels      = { poc = "canary" }
    }
  }
}
