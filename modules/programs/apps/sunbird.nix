{
  lib,
  pkgs,
  inputs,
  ...
}: let
  inherit (inputs) sunbird;
  loader = sunbird.packages.x86_64-linux.site-local.parts.linux-x86_64;
  inherit (sunbird.packages.x86_64-linux) plugins;
  release = (lib.importJSON "${sunbird}/web/discord.json").distros.linux-x86_64;
  discord =
    pkgs.runCommand "discord-phoenix-${release.version}" {nativeBuildInputs = [pkgs.brotli];}
    ''
      mkdir $out
      brotli -dc ${pkgs.fetchurl {inherit (release) url sha256;}} | tar -x --strip-components=1 -C $out files
    '';
  patched =
    pkgs.runCommand "sunbird" {nativeBuildInputs = [pkgs.jq pkgs.nukeReferences];}
    ''
      mkdir $out
      install ${loader}/libphoenix-linux-x86_64.so $out/libphoenix.so
      nuke-refs $out/libphoenix.so
      for plugin in member-count translate; do
        base64 -w0 ${plugins}/plugins/$plugin.wasm | jq -Rs "{\"$plugin.wasm\": .}"
      done | jq -s add > $out/libplm.plugins.so
    '';
  item = pkgs.makeDesktopItem {
    name = "sunbird";
    desktopName = "Sunbird";
    exec = "sunbird %U";
    icon = "${sunbird}/crates/ui-desktop/src/tools.sunbird.Sunbird.png";
    startupWMClass = "com.discord.libdiscord";
  };
in {
  environment.systemPackages = [
    (pkgs.buildFHSEnv (pkgs.appimageTools.defaultFhsEnvArgs
      // {
        name = "sunbird";
        runScript = "env LD_PRELOAD=${patched}/libphoenix.so SUNBIRD_DISCORD_VERSION=${release.version} ${discord}/bin/discord-phoenix";

        extraInstallCommands = "cp -r ${item}/share $out/share";
      }))
  ];
}
