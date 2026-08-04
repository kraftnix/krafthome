{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    getBin
    mapAttrs
    mkIf
    ;
  mkFirejail =
    name:
    {
      executableName ? name,
      packageName ? executableName,
      executable ? "${getBin pkgs.${packageName}}/bin/${executableName}",
      profile ? { },
      profileUpstream ? "${pkgs.firejail}/etc/firejail/${executableName}.profile",
      desktop ? "",
      extraArgs ? [ ],
      ...
    }:
    {
      inherit executable extraArgs;
      desktop = mkIf (desktop != "") desktop;
      profile = lib.mkMerge [
        { use = profileUpstream; }
        profile
      ];
    };
in
{
  programs.firejail.enable = true;
  programs.firejail.wrappedBinaries = mapAttrs mkFirejail {
    tshark = { };
    mpv = { };
    wireshark = { };
    zathura = { };
  };
}
