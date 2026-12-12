# Cloudflare

Tunnel, DNS and redirects for ravithapa.com and salon.ravithapa.com. The
tunnel connects out from the server, so no ports are open at home.

Runs on the server as root, in `/opt/salon/infra/cloudflare`. The state is in
`/etc/salon/terraform` and holds the tunnel token, so keep it private.

```bash
./tf.sh init
./tf.sh plan -out /state/plan
./tf.sh apply /state/plan
./tf.sh output -raw tunnel_token # for TUNNEL_TOKEN in the secrets file
```

It asks for a Cloudflare API token and doesn't store it. Permissions:

| Scope                     | Permission        | Level |
| ------------------------- | ----------------- | ----- |
| Account                   | Cloudflare Tunnel | Edit  |
| Zone (ravithapa.com only) | Zone              | Read  |
| Zone (ravithapa.com only) | DNS               | Edit  |
| Zone (ravithapa.com only) | Zone Settings     | Edit  |
| Zone (ravithapa.com only) | Single Redirect   | Edit  |

Automatic Web Analytics is turned off by hand in the dashboard, its script
breaks the portfolio CSP.

If `init` is slow, put the provider zip from its GitHub release in
`/var/cache/terraform-plugins/registry.terraform.io/cloudflare/cloudflare/`.
The lock file still checks it.
