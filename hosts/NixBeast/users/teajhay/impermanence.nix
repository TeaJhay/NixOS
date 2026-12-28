_: let
  user = baseNameOf ./.;
in {
  sys.impermanence = {
    enable = true;
    inherit user;
    directories = [
      ".java"
      ".ssh"
      ".gnupg"
      ".thunderbird"
      ".steam"
      ".config/gh"
      ".config/jj/repos"
      ".config/zen"
      ".config/YouTube Music"
      ".config/vesktop"
      ".config/millennium"
      ".config/heroic"
      ".config/yazi/flavors/noctalia.yazi"
      ".config/AmethystModManager"
      ".local/share/direnv"
      ".local/share/PrismLauncher"
      ".local/share/Steam"
      ".local/share/applications"
      ".local/share/krita"
      ".local/share/flatpak"
      ".local/share/icons"
      ".local/share/keyrings"
      ".local/share/nvim"
      ".local/share/stremio"
      ".local/share/zoxide"
      ".local/state/wireplumber"
      ".local/state/noctalia"
      ".local/share/modprobed-db"
      ".local/state/nix/profiles"
      ".local/share/millennium"
      ".local/share/heroic"
      ".var/app"
      ".var/testtest"
      ".cache/tealdeer"
      ".cache/nix"
      "Dev/vfs"
    ];
    files = [
      ".gitconfig"
      {
        target = ".config/mimeapps.list";
        method = "symlink";
      }
      {
        target = ".config/nvim/lua/matugen.lua";
        method = "symlink";
      }
      {
        target = ".config/nvim/lua/matugen-template.lua";
        method = "symlink";
      }
      {
        target = "~/.config/nvim/lua/matugen_overrides.lua";
        method = "symlink";
      }

      {
        target = ".config/kitty/themes/noctalia.conf";
        method = "symlink";
      }
      {
        target = ".zsh_history";
        method = "symlink";
      }
      ".config/jjui/config.toml"
    ];
  };
}
