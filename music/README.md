# Music

Navidrome streams the library, Lidarr organizes it, Prowlarr finds releases
and qBittorrent downloads them. Everything is reached over Tailscale only,
through the [proxy](../proxy), nothing is public.

| Service     | Port (localhost) | URL                                 |
| ----------- | ---------------- | ----------------------------------- |
| navidrome   | 4533             | `https://music.ravithapa.com`       |
| lidarr      | 8686             | `https://lidarr.ravithapa.com`      |
| qbittorrent | 8090             | `https://qbittorrent.ravithapa.com` |
| prowlarr    | 9696             | `https://prowlarr.ravithapa.com`    |

## Storage

`/srv/music` is a 30G LV (`ubuntu-vg/music`, ext4, in fstab):

```bash
sudo lvcreate -n music -L 30G ubuntu-vg
sudo mkfs.ext4 -L music /dev/ubuntu-vg/music
sudo mkdir -p /srv/music
echo '/dev/mapper/ubuntu--vg-music /srv/music ext4 defaults,noatime 0 2' | sudo tee -a /etc/fstab
sudo systemctl daemon-reload && sudo mount -a
```

Folders, owned by uid 1000 (check with `id -u`, change `compose.yml` if it
differs):

```bash
sudo mkdir -p /srv/music/{library,downloads,inbox}
sudo chown -R 1000:1000 /srv/music
sudo install -d -o 1000 -g 1000 /var/lib/music/navidrome
```

## Start

In `/opt/homelab/music`:

```bash
docker compose up -d
docker compose ps
```

## First run

- Navidrome: open the URL, create the admin user, then a normal user for the
  phone.
- Lidarr: Settings > Authentication > Forms, root folder `/srv/music/library`,
  quality profile lossy (MP3 320 / AAC), the LV is small.
- iPhone: Amperfy, server = the Navidrome URL, mark albums for offline.

## Downloads

There is no VPN, so torrent peers see the home IP. qBittorrent only connects
out: its torrent port isn't published, and nothing is forwarded on the router.

qBittorrent, first login with the temporary password from
`docker compose logs qbittorrent`, then in Options:

- Web UI: new username and password, bypass auth for localhost off,
  clickjacking and CSRF protection on
- Connection: UPnP / NAT-PMP off
- BitTorrent: encryption allowed, seeding limit ratio 1.0, then remove torrent
  and its files (lidarr hardlinks into the library, so that copy stays)
- Speed: upload limit, e.g. 1 MiB/s
- Downloads: default save path `/srv/music/downloads`

Prowlarr: Settings > General > Authentication Forms. Add indexers, then
Settings > Apps > Lidarr, server `http://lidarr:8686`, prowlarr server
`http://prowlarr:9696`, API key from Lidarr > Settings > General.

Lidarr: Settings > Download Clients > qBittorrent, host `qbittorrent`, port
8090, category `lidarr`. Settings > Media Management: use hardlinks on, minimum
free space 2000 MB, since the LV is small.

## Recommendations

Similar artists, top songs and artist radio work out of the box: navidrome
asks deezer and listenbrainz (default `ND_AGENTS`). Results only include
what is already in the library, new music comes in through lidarr.

- scrobbling: each user, Personal settings > Scrobble to ListenBrainz, paste
  the token from listenbrainz.org/settings
- daily/weekly playlists from listenbrainz:
  [listenbrainz-daily-playlist](https://github.com/kgarner7/navidrome-listenbrainz-daily-playlist)
  plugin, in `/var/lib/music/navidrome/plugins`, then enable it under
  Plugins in the admin ui
- last.fm is left out: since 2026-12-01 free api keys only scrobble

## Isolation

- two networks: `stream` (navidrome) and `arr` (lidarr, prowlarr,
  qbittorrent). navidrome and the downloaders can't reach each other, and
  neither can reach the salon networks
- no docker socket, no host network, nothing published except on 127.0.0.1
- qbittorrent only mounts `downloads/`, navidrome mounts the library read-only
- all caps dropped; the linuxserver images keep CHOWN, SETUID, SETGID and
  DAC_OVERRIDE, which s6 needs to drop to uid 1000
- memory, cpu and pid limits on every container

- the host drops anything from these networks to private ranges (lan,
  tailnet, other docker networks), see `server/roles/docker_isolation`. dns
  goes to 1.1.1.1 / 9.9.9.9 because the lan resolver is blocked too

## Upgrade

Change the tag and digest in `compose.yml`, then `docker compose up -d`.
