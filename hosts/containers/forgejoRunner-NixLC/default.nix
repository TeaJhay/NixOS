{config, ...}: {
  sys = {
    enable = true;
    role = "lxc-virt";
    unfreeSoftware = true;
    platform = "x86_64-linux";
    virtual = {
      enable = true;
      proxmox.enable = true;
    };
    services = {
      forgejo.runner = {
        enable = true;
        uuid = "9f3fb12b-937e-426c-a721-c56aade2a489";
      };
    };
  };
}
