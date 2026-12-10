# Infra

NixOS for `ardelia`, the media stack it runs, and the Debian VMs it hosts:
`tsuzuri` for agent work and `asobi` for the Minecraft server.

## Deploy

On ardelia, from a checkout at `~/infra`:

```sh
sudo nixos-rebuild switch --flake ~/infra#ardelia
```

## Media

The media stack's compose file and guides are in [`media/`](media/README.md).

## VMs

Create a VM on ardelia:

```sh
nix shell nixpkgs#virt-manager nixpkgs#qemu nixpkgs#libvirt nixpkgs#cloud-utils nixpkgs#curl
sudo env "PATH=$PATH" bash hosts/<vm>/create.sh
```

The cloud-init seed holds no secrets. Finish setup through the QEMU guest agent,
which also works when SSH or Tailscale is broken. `guest-exec` returns a PID;
poll `guest-exec-status` with it and decode `out-data` with `base64 -d`.

```sh
sudo virsh qemu-agent-command <vm> \
  '{"execute":"guest-exec","arguments":{"path":"/usr/bin/cloud-init","arg":["status","--wait"],"capture-output":true}}'
sudo virsh qemu-agent-command <vm> '{"execute":"guest-exec-status","arguments":{"pid":<pid>}}'
```

Then enroll Tailscale the same way and approve the login URL:

| VM | `tailscale up` arguments |
|---|---|
| tsuzuri | `--advertise-tags=tag:tsuzuri --accept-routes=false --ssh=false` |
| asobi | `--login-server=https://hs.ponpost.com --advertise-tags=tag:prod --accept-routes=false --ssh` |

asobi's sudo needs a password; set it with
`sudo virsh set-user-password asobi jamesblair '<password>'`.

Network isolation: tsuzuri and uoacys sit on libvirt's NAT network behind the
`vm-isolation` filter in `modules/`, which blocks private addresses other
than DHCP and DNS. asobi uses macvtap on `eno1` to get its own LAN address for
the 25565 forward; ufw inside it is its only LAN boundary.
