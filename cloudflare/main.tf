locals {
  domain   = "ravithapa.com"
  hostname = "salon.${local.domain}"
}

data "cloudflare_zone" "this" {
  filter = {
    name = local.domain
  }
}

resource "cloudflare_zero_trust_tunnel_cloudflared" "homelab" {
  account_id = data.cloudflare_zone.this.account.id
  name       = "homelab"
  config_src = "cloudflare"
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "homelab" {
  account_id = data.cloudflare_zone.this.account.id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.homelab.id

  config = {
    ingress = [
      {
        hostname = local.hostname
        service  = "http://nginx:8080"
      },
      {
        hostname = local.domain
        service  = "http://portfolio:8080"
      },
      # last rule has to be a catch-all
      {
        service = "http_status:404"
      },
    ]
  }
}

resource "cloudflare_dns_record" "salon" {
  zone_id = data.cloudflare_zone.this.zone_id
  name    = local.hostname
  type    = "CNAME"
  content = "${cloudflare_zero_trust_tunnel_cloudflared.homelab.id}.cfargotunnel.com"
  proxied = true
  ttl     = 1 # auto
}

resource "cloudflare_dns_record" "portfolio" {
  zone_id = data.cloudflare_zone.this.zone_id
  name    = local.domain
  type    = "CNAME"
  content = "${cloudflare_zero_trust_tunnel_cloudflared.homelab.id}.cfargotunnel.com"
  proxied = true
  ttl     = 1
}

# never reaches the tunnel, redirected below
resource "cloudflare_dns_record" "www" {
  zone_id = data.cloudflare_zone.this.zone_id
  name    = "www.${local.domain}"
  type    = "CNAME"
  content = local.domain
  proxied = true
  ttl     = 1
}

resource "cloudflare_ruleset" "redirects" {
  zone_id = data.cloudflare_zone.this.zone_id
  name    = "redirects"
  kind    = "zone"
  phase   = "http_request_dynamic_redirect"

  rules = [
    {
      ref         = "www_to_apex"
      description = "www to apex"
      expression  = "(http.host eq \"www.${local.domain}\")"
      action      = "redirect"
      action_parameters = {
        from_value = {
          status_code           = 301
          preserve_query_string = true
          target_url = {
            expression = "concat(\"https://${local.domain}\", http.request.uri.path)"
          }
        }
      }
    },
  ]
}

# these are for the whole domain
resource "cloudflare_zone_setting" "always_use_https" {
  zone_id    = data.cloudflare_zone.this.zone_id
  setting_id = "always_use_https"
  value      = "on"
}

resource "cloudflare_zone_setting" "min_tls_version" {
  zone_id    = data.cloudflare_zone.this.zone_id
  setting_id = "min_tls_version"
  value      = "1.2"
}

# its scripts break the portfolio csp
resource "cloudflare_zone_setting" "rocket_loader" {
  zone_id    = data.cloudflare_zone.this.zone_id
  setting_id = "rocket_loader"
  value      = "off"
}

data "cloudflare_zero_trust_tunnel_cloudflared_token" "homelab" {
  account_id = data.cloudflare_zone.this.account.id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.homelab.id
}

# private apps: public names, but they point at the tailnet ip, so only
# tailnet devices can connect. not proxied, cloudflare can't reach 100.x
locals {
  private_hosts = ["music", "lidarr", "prowlarr", "qbittorrent"]
}

resource "cloudflare_dns_record" "private" {
  for_each = toset(local.private_hosts)

  zone_id = data.cloudflare_zone.this.zone_id
  name    = "${each.key}.${local.domain}"
  type    = "A"
  content = var.tailnet_ip
  proxied = false
  ttl     = 1
  comment = "tailnet only, see proxy/"
}
