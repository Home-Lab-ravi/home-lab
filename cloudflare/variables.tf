variable "tailnet_ip" {
  description = "tailscale ipv4 of the server, `tailscale ip -4`. set in terraform.tfvars on the server"
  type        = string

  validation {
    condition     = can(cidrhost("${var.tailnet_ip}/32", 0)) && startswith(var.tailnet_ip, "100.")
    error_message = "Must be the server's 100.x tailscale address."
  }
}
