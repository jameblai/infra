#!/usr/bin/env python3
"""Keep qBittorrent's listen port synced to one of Gluetun's forwarded ports.

Gluetun requests VPN_PORT_FORWARDING_PORTS_COUNT ports from the provider
(currently 2 on ProtonVPN). slskd's native Gluetun integration always takes
the first port, so this script assigns qBittorrent the second one
(PORT_INDEX=1).

Loop, every POLL_INTERVAL seconds:
  1. GET Gluetun's /v1/portforward and pick ports[PORT_INDEX].
  2. GET qBittorrent's /api/v2/app/preferences and compare listen_port.
  3. POST /api/v2/app/setPreferences when they differ.

Fail-closed behavior (mirrors the old VPN_PORT_FORWARDING_DOWN_COMMAND):
when Gluetun reports no usable ports, qBittorrent is bound to loopback with
listen_port 0 until a port is available again.

qBittorrent authentication relies on "Bypass authentication for clients on
localhost" (no credentials needed from inside Gluetun's network namespace).

Only the standard library is used. Never exits on transient errors; every
iteration is independent so the script reconverges after restarts, reconnects
and port rotations.
"""

import json
import sys
import time
import traceback
import urllib.error
import urllib.parse
import urllib.request

GTN_URL = "http://127.0.0.1:8000"
QBT_URL = "http://127.0.0.1:8080"
PORT_INDEX = 1
POLL_INTERVAL = 30
QBIT_IFACE = "tun0"
HTTP_TIMEOUT = 10


def log(msg):
    print(f"[port-sync] {msg}", flush=True)


def http_get_json(url):
    req = urllib.request.Request(url, method="GET")
    with urllib.request.urlopen(req, timeout=HTTP_TIMEOUT) as resp:
        return json.load(resp)


def http_post_form(url, fields):
    data = urllib.parse.urlencode(fields).encode()
    req = urllib.request.Request(url, data=data, method="POST")
    with urllib.request.urlopen(req, timeout=HTTP_TIMEOUT) as resp:
        return resp.status


def read_forwarded_port():
    """Return the assigned forwarded port, 0 when qBittorrent should fail
    closed (no usable ports at all), or None when state should be held
    (Gluetun unreachable, or fewer ports than PORT_INDEX needs)."""
    try:
        body = http_get_json(f"{GTN_URL}/v1/portforward")
    except Exception as exc:
        log(f"gluetun control server unreachable, holding state: {exc}")
        return None
    ports = body.get("ports") or []
    if len(ports) <= PORT_INDEX:
        log(
            f"only {len(ports)} forwarded port(s) available, "
            f"qBittorrent needs index {PORT_INDEX}; failing closed"
        )
        return 0
    return int(ports[PORT_INDEX] or 0)


def read_qbit_preferences():
    try:
        return http_get_json(f"{QBT_URL}/api/v2/app/preferences")
    except urllib.error.HTTPError as exc:
        if exc.code == 403:
            log(
                "qBittorrent returned 403; enable Web UI > "
                "'Bypass authentication for clients on localhost'"
            )
        else:
            log(f"qBittorrent preferences request failed: HTTP {exc.code}")
        return None
    except Exception as exc:
        log(f"qBittorrent unreachable, holding state: {exc}")
        return None


def apply_qbit_port(port):
    """Push a listen port to qBittorrent. Port 0 + lo interface means
    fail-closed (no inbound port, bound to loopback)."""
    payload = {
        "listen_port": port,
        "current_network_interface": QBIT_IFACE if port else "lo",
        "random_port": False,
        "upnp": False,
    }
    body = http_post_form(
        f"{QBT_URL}/api/v2/app/setPreferences", {"json": json.dumps(payload)}
    )
    log(f"qBittorrent setPreferences applied (port={port}): HTTP {body}")


def reconcile_once():
    port = read_forwarded_port()
    if port is None:
        return
    prefs = read_qbit_preferences()
    if prefs is None:
        return
    current = int(prefs.get("listen_port") or 0)
    iface = prefs.get("current_network_interface")
    expected_iface = QBIT_IFACE if port else "lo"
    if (
        current == port
        and iface == expected_iface
        and not prefs.get("random_port")
        and not prefs.get("upnp")
    ):
        return
    log(f"updating qBittorrent listen_port {current} -> {port}")
    try:
        apply_qbit_port(port)
    except urllib.error.HTTPError as exc:
        log(f"qBittorrent setPreferences failed: HTTP {exc.code}")
    except Exception as exc:
        log(f"qBittorrent setPreferences failed: {exc}")


def main():
    log(
        f"starting: gluetun={GTN_URL} qbittorrent={QBT_URL} "
        f"port_index={PORT_INDEX} iface={QBIT_IFACE} "
        f"interval={POLL_INTERVAL}s"
    )
    while True:
        try:
            reconcile_once()
        except Exception:
            log(f"unexpected error, will retry:\n{traceback.format_exc()}")
        time.sleep(POLL_INTERVAL)


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        sys.exit(0)
