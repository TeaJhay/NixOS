_: {
  sys = {
    enable = true;
    role = "wsl";
    unfreeSoftware = true;
    platform = "x86_64-linux";
    hardware = {
      machine-id = "adc9739f3848493583b4e01eaf86fcfe";
      modules = [
        "ssd"
      ];
    };
    networking.hostName = "Workhole";
    services = {
      ssh.enable = true;
    };
    # TODO: change options from ``category.xyz.enable`` to ``category.xyz = true/false`` or ``category = []``
    # NOTE: potentially a system for enabling programs via a [list] and then configuring them by expanding them like ``cli.<service>.option`` so even if the program is configured, not having it in the programs list means it doesn't enable.
    cli = {
      p7z.enable = true;
      bat.enable = true;
      btop.enable = true;
      eza.enable = true;
      fd.enable = true;
      fzf.enable = true;
      ripgrep.enable = true;
      starship.enable = true;
      tealdeer.enable = true;
      trash.enable = true;
      zoxide.enable = true;
      zsh.enable = true;
    };
  };
}
