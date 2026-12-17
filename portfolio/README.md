# Portfolio site

[ravithapa.com](https://github.com/TRavi107/ravithapa.com), one static
container without secrets or data. It joins the `edge` network of the
[salon stack](../compose), where cloudflared runs, so that stack has to be up
first. No ports are published.

As root, in `/opt/salon/infra/homelab/portfolio`:

```bash
git pull
./deploy.sh
```

To ship a new version, change the digest in `compose.yml` in a PR. To roll
back, revert that PR and deploy again.
