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

slskd gets a forwarded port through its native Gluetun integration
(`SLSKD_VPN=true`, `SLSKD_VPN_PORT_FORWARDING=true` in `compose.yaml`). It
polls Gluetun's control server every few seconds, takes the first of the two
forwarded ports, and delays its Soulseek login until the VPN and port are
ready; if the VPN drops, it disconnects from Soulseek. qBittorrent owns the
second port via the `port-sync` service (see the qBittorrent guide). No
manual port configuration is needed: never hardcode the Soulseek listen
port, since both public ports rotate whenever the tunnel reconnects.

Gluetun's control server is bound to loopback inside its own network
namespace and exposes only read access to the forwarded ports and public IP
(see `gluetun/auth-config.toml`); slskd reaches it at
`http://127.0.0.1:8000`.

Soularr's WebUI has no authentication. It binds only to loopback port `8265`
and is exposed as the `soularr` Tailscale service. Inspect it at
`https://soularr.<tailnet>.ts.net` and edit its runtime `config.ini` on the
host when needed. `docker compose logs soularr` remains useful for startup and
search progress.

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
