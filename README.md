# homelab

The homelab server and everything on it that isn't the salon app. The salon
stack is in salon-infra.

| Folder                   | What                                            |
| ------------------------ | ----------------------------------------------- |
| [server](server)         | Ansible playbook for the Ubuntu Server laptop   |
| [cloudflare](cloudflare) | tunnel, DNS and redirects for ravithapa.com     |
| [portfolio](portfolio)   | ravithapa.com, one static container             |
| [proxy](proxy)           | Traefik, private names like music.ravithapa.com |
| [music](music)           | Navidrome, Lidarr, Prowlarr, qBittorrent        |

Cloned to `/opt/homelab` on the server.
