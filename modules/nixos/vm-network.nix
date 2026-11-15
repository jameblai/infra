{ pkgs, ... }:
{
  systemd.tmpfiles.rules = [ "d /var/lib/libvirt/boot 0755 root root -" ];

  systemd.services.vm-network-filters = {
    description = "Install VM libvirt network isolation";
    wantedBy = [ "multi-user.target" ];
    after = [ "libvirtd.service" ];
    requires = [ "libvirtd.service" ];
    before = [ "libvirt-guests.service" ];
    path = [ pkgs.libvirt ];
    script = ''
      set -e
      virsh --connect qemu:///system nwfilter-define ${./vm-isolation.xml}
      virsh --connect qemu:///system nwfilter-define ${../../hosts/tsuzuri/network-filter.xml}
      virsh --connect qemu:///system nwfilter-define ${../../hosts/uoacys/network-filter.xml}
    '';
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
  };
}
