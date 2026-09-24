# Soularr and slskd

slskd downloads from Soulseek. Soularr reads Lidarr's wanted albums, searches
through slskd, and asks Lidarr to import completed downloads.

## Runtime paths

| Service | Path | Purpose |
| --- | --- | --- |
| slskd | `/downloads/complete` | Completed downloads |
| slskd | `/downloads/incomplete` | Partial downloads |
| Soularr | `/downloads` | The same completed-download directory |
| Lidarr | `/data/soulseek/complete` | The same completed-download directory |

The different container paths point to the same host directory. Keep Soularr's
two `download_dir` settings exactly as shown in `soularr.ini.example`.

## Create the secret files

After applying the NixOS configuration, create the slskd environment file:

```sh
install -m 0600 ~/media/slskd.env.example /srv/media/secrets/slskd.env
```

Enter the Soulseek username and password, choose separate slskd WebUI
credentials, and generate the API and JWT keys:

```sh
openssl rand -hex 32
```

Use a different generated value for each key. Soularr uses `SLSKD_API_KEY`.

Create Soularr's configuration next:

```sh
install -m 0600 ~/media/soularr.ini.example \
  /srv/media/appdata/soularr/config.ini
```

Replace the slskd API key immediately. Lidarr generates its API key after its
first start, under `Settings > General > Security`. Replace the Lidarr
`change-me` value before starting Soularr.

## Network boundary

slskd shares Gluetun's network namespace. Its WebUI is available through the
`slskd` Tailscale service, while Soularr reaches it at `http://gluetun:5030`.
Soulseek traffic therefore uses the VPN.

The VPN provider currently supplies one forwarded port, and qBittorrent owns
it. slskd can make outbound connections but does not receive that forwarded
port. This may reduce search results or prevent transfers with peers that also
lack an inbound port. Giving slskd a forwarded port needs either a second VPN
tunnel or a deliberate decision to move the existing port away from
qBittorrent.

Soularr's unauthenticated WebUI is disabled. Inspect it with
`docker compose logs soularr` and edit its runtime `config.ini` on the host.

## First-run checks

1. Start Lidarr and slskd first.
2. Sign in to the slskd Tailscale service with the WebUI credentials from
   `slskd.env` and confirm it connects to Soulseek.
3. Copy Lidarr's API key into Soularr's `config.ini`.
4. Start Soularr and check its logs.
5. Add one monitored album in Lidarr and inspect Soularr's first match before
   allowing a larger wanted queue.

References:

- [slskd configuration](https://github.com/slskd/slskd/blob/master/docs/config.md)
- [Soularr setup and configuration](https://github.com/mrusse/soularr)
