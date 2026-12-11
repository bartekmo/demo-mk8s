output "node_mlb_ranges" {
  description = "mlb /24 routed to each node (alias IP range)"
  value       = zipmap(google_compute_instance.mk8s[*].name, local.node_mlb_ranges)
}

output "lb_ip" {
  description = "Public IP of the external proxy Network Load Balancer"
  value       = google_compute_global_address.lb.address
}

output "argocd_url" {
  description = "Argo CD UI (create DNS A record argocd.<dns_root> -> lb_ip)"
  value       = "https://argocd.${var.dns_root}"
}

output "authentik_url" {
  description = "authentik IdP (create DNS A record auth.<dns_root> -> lb_ip)"
  value       = "https://auth.${var.dns_root}"
}

# terraform output -raw demo_password
output "demo_password" {
  description = "Password of the demo user (log in at authentik_url)"
  value       = random_password.login["demo"].result
  sensitive   = true
}

# break-glass admin accounts, for troubleshooting only
output "akadmin_password" {
  description = "Password of authentik's built-in admin akadmin (set on authentik's first start)"
  value       = random_password.login["akadmin"].result
  sensitive   = true
}

output "gitlab_root_password" {
  description = "Password of GitLab's root user, at <gitlab_url>/users/sign_in?auto_sign_in=false (set on GitLab's first start)"
  value       = random_password.login["gitlab-root"].result
  sensitive   = true
}

output "gitlab_url" {
  description = "GitLab (DNS: gitlab.<dns_root> and registry.<dns_root> -> lb_ip; SSH on lb_ip:22)"
  value       = "https://gitlab.${var.dns_root}"
}

output "blog_url" {
  description = "WordPress (DNS: blog.<dns_root> -> lb_ip); runs once demo-apps/wordpress was pushed and built"
  value       = "https://blog.${var.dns_root}"
}
