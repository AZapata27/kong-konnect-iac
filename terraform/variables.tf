variable "konnect_region" {
  description = "Región del org de Konnect (Assist Consultores = us)."
  type        = string
  default     = "us"
}

variable "control_planes" {
  description = <<-EOT
    Control planes híbridos de las demos. La clave es el nombre en Konnect.
    Para agregar una demo nueva basta con añadir una entrada (y su certificado en terraform/certs/<nombre>.crt).
  EOT
  type = map(object({
    description = string
    labels      = optional(map(string), {})
  }))
  default = {
    "canary-release-demo" = {
      description = "Demo canary release con decK (repo kong-canary-release-demo)"
      labels      = { demo = "canary" }
    }
    "mcp-demo" = {
      description = "Demo de APIs a MCP seguro con decK (repo kong-mcp-demo)"
      labels      = { demo = "mcp" }
    }
  }
}
