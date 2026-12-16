_: {
  sys = {
    enable = true;
    role = "lxc-virt";
    unfreeSoftware = true;
    platform = "x86_64-linux";
    virtual = {
      enable = true;
      proxmox.enable = true;
    };
    services = {continuwuity.enable = true;};
  };
}
