# Create asobi

Create a bare Debian VM on ardelia for the team's Minecraft server: 4 vCPUs,
6 GiB RAM and a thin-provisioned 50 GiB disk. It joins the Headscale tailnet at
`hs.ponpost.com` with Tailscale SSH enabled.

Cloud-init applies the uoacys base setup and nothing more:

- Hostname `asobi`, timezone `Pacific/Auckland`, and the uoacys package list.
- The `en_US.UTF-8` locale, which macOS SSH clients request.
- User `jamesblair` in `sudo` and `uoacys`, with your ECDSA key. The password
  starts locked; set one before using sudo (below).
- SSH key-only login with root login disabled.
- Unattended security upgrades.
- Tailscale installed, but not enrolled.
- ufw: deny incoming, allow outgoing, allow everything on `tailscale0`.
  No ports are open on the LAN yet, including 25565.
- Docker Engine from Docker's Debian repository, with `local` log rotation, the
  `proxy` network and a weekly image prune timer.
- `/srv/asobi`, owned by `root:uoacys`, setgid, group read-write by default.

Docker-published ports bypass ufw, as on uoacys.

The NIC is macvtap on `eno1`, so the router assigns asobi a LAN address. The
host's libvirt isolation filter is not attached; ufw is the LAN boundary.
Ardelia cannot reach asobi over macvtap. Use Tailscale or the guest agent.

## Create

Run from the repository on ardelia:

```sh
nix shell nixpkgs#virt-manager nixpkgs#qemu nixpkgs#libvirt nixpkgs#cloud-utils nixpkgs#curl
sudo env "PATH=$PATH" bash hosts/asobi/create.sh
```

The script verifies the Debian image's SHA512 checksum and refuses to overwrite
an existing VM or disk. The cloud-init seed stays at
`/var/lib/libvirt/boot/asobi-seed.iso`.

## Finish setup through the guest agent

Wait for cloud-init:

```sh
sudo virsh -c qemu:///system qemu-agent-command asobi \
  '{"execute":"guest-exec","arguments":{"path":"/usr/bin/cloud-init","arg":["status","--wait"],"capture-output":true}}'
sudo virsh -c qemu:///system qemu-agent-command asobi \
  '{"execute":"guest-exec-status","arguments":{"pid":123}}'
```

Use the PID from the first command. Wait for `exited: true` and exit code 0,
and decode `out-data` with `base64 -d`.

Set the sudo password. This prompts on ardelia's terminal:

```sh
read -rs pw && sudo virsh -c qemu:///system set-user-password asobi jamesblair "$pw"; unset pw
```

Enroll in Headscale with Tailscale SSH on:

```sh
sudo virsh -c qemu:///system qemu-agent-command asobi \
  '{"execute":"guest-exec","arguments":{"path":"/usr/bin/tailscale","arg":["up","--login-server=https://hs.ponpost.com","--advertise-tags=tag:prod","--accept-routes=false","--ssh","--timeout=60s"],"capture-output":true}}'
```

Read its output with `guest-exec-status` and register the node on the
Headscale server with the command in the login URL. It uses `tag:prod`, the
same tag as uoacys, so the Headscale policy must already let your user own it.
Keep pre-auth keys out of the seed and the repo.

## Verify

From perlica:

```sh
ssh jamesblair@asobi
cloud-init status --long
nproc; free -h
sudo ufw status verbose
sudo sshd -T | grep -E 'passwordauthentication|kbdinteractiveauthentication|permitrootlogin'
systemctl is-active qemu-guest-agent tailscaled docker docker-prune.timer
tailscale debug prefs | grep -i runssh
sudo docker network ls | grep proxy
getfacl /srv/asobi
```

On ardelia, check `virsh dominfo asobi` for autostart and
`virsh dumpxml asobi` for `freePageReporting='on'` and the `direct` interface.

## Later

Not done here: the router DHCP reservation and 25565 forward, a ufw rule for
25565, Headscale ACLs (asobi shares `tag:prod` with uoacys), team accounts,
backups and the game server itself.
