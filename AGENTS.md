Treat requests to install, remove, upgrade, or configure software on ardelia or its VMs as changes to this repository, then validate them. Leave the machines unchanged unless the user explicitly asks to apply the configuration.

Where each change goes:

- ardelia (NixOS): `hosts/ardelia/` and `modules/`. Validate with `nix build .#nixosConfigurations.ardelia.config.system.build.toplevel`, on ardelia or in CI; perlica has no Nix.
- Media stack: `media/`.
- VM definitions and cloud-init: `hosts/<vm>/`. Software inside tsuzuri belongs to `~/dotfiles`.
