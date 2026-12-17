# Proxy

Traefik in front of the private apps, so they have real names and a real
certificate instead of ports:

| URL                                 | App         |
| ----------------------------------- | ----------- |
| `https://music.ravithapa.com`       | navidrome   |
| `https://lidarr.ravithapa.com`      | lidarr      |
| `https://prowlarr.ravithapa.com`    | prowlarr    |
| `https://qbittorrent.ravithapa.com` | qbittorrent |

The names are public DNS records ([cloudflare](../cloudflare)) pointing at the
server's tailscale IP, so only tailnet devices can connect. Nothing listens on
the LAN or the internet:

```
tailnet :443 / :80 -> tailscale serve (tcp) -> traefik 127.0.0.1:8443 / :8081 -> app on 127.0.0.1
```

- One wildcard cert for `*.ravithapa.com` from Let's Encrypt, dns-01 through
  Cloudflare, so the apps never have to be reachable from outside.
- `:80` only redirects to https. Lidarr and Prowlarr build `http://` redirects
  because they only trust forwarded headers from their own loopback.
- Host network, but traefik only listens on 127.0.0.1. Routes are in
  `dynamic.yml`, there is no docker socket.

## Setup

Cloudflare API token: My Profile > API Tokens > Create Token > "Edit zone
DNS" template, zone `ravithapa.com` only. Then on the server:

```bash
sudo install -d -m 750 -o root -g 10002 /etc/homelab
sudo install -m 440 -o root -g 10002 /dev/null /etc/homelab/cloudflare-dns-token
sudoedit /etc/homelab/cloudflare-dns-token   # paste the token
sudo install -d -m 700 -o 10002 -g 10002 /var/lib/proxy
```

DNS records, in `/opt/homelab/cloudflare`:

```bash
echo "tailnet_ip = \"$(tailscale ip -4)\"" | sudo tee terraform.tfvars
sudo ./tf.sh plan -out /state/plan    # 4 new A records, nothing else
sudo ./tf.sh apply /state/plan
```

Start, then point the tailnet ports at it:

```bash
cd /opt/homelab/proxy
sudo docker compose up -d
sudo docker compose logs -f traefik   # wait for the cert, about a minute
sudo tailscale serve reset
sudo tailscale serve --bg --tcp 443 tcp://127.0.0.1:8443
sudo tailscale serve --bg --tcp 80 tcp://127.0.0.1:8081
sudo tailscale serve status
```

## New app

Add a router and a service to `dynamic.yml` (traefik reloads it by itself)
and the name to `private_hosts` in `cloudflare/main.tf`.
