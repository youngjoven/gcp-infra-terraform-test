output "firewall_rules" {
  description = "List of created firewall rule names"
  value = concat(
    [google_compute_firewall.allow_internal.name],
    [google_compute_firewall.allow_health_checks.name],
    length(var.authorized_networks) > 0 ? [google_compute_firewall.allow_ssh[0].name] : []
  )
}
