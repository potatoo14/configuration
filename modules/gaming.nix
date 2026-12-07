{
  pkgs,
  extraArgs,
  ...
}: {
  # the xanmod kernel sets the cpu governor to performance by default
  # which makes a lot of sense in a desktop
  # why even bother with gamemode in the first place?
  programs = {
    steam = {
      enable = true;
      extraCompatPackages =
        if extraArgs.username == "user"
        then [pkgs.dw-proton-bin]
        else [];
      package = pkgs.steam.override {
        extraEnv = {
          MANGOHUD = true;
          PROTON_USE_XALIA = false; # i don't use controllers and dwproton's xalia has a high cpu usage bug
        };
        # (SDL2) specifically to fix tf2 input handing bug
        # wierd interaction with mastercomfig null-cancelling movment
        extraLibraries = p:
          with p; [
            SDL2
            libvdpau # for remote play together
          ];
      };
    };
  };
  nixpkgs.overlays = [
    (final: prev: {
      dw-proton-bin = prev.proton-ge-bin.overrideAttrs (oldAttrs: rec {
        pname = "dw-proton-bin";
        version = "dwproton-11.0-17";
        src = prev.fetchzip {
          url = "https://dawn.wine/dawn-winery/dwproton/releases/download/${version}/${version}-x86_64.tar.xz";
          hash = "sha256-58pd22pNMz+lyp7xYn/nxE6Kere4gh3OiHUwuGsoXfk=";
        };
        preFixup = "";
      });
      prismlauncher-unwrapped = prev.prismlauncher-unwrapped.overrideAttrs (oldAttrs: rec {
        version = "9.4";
        src = final.fetchFromGitHub {
          owner = "Diegiwg";
          repo = "PrismLauncher-Cracked"; # drm-free fork
          rev = "refs/tags/${version}";
          hash = "sha256-Ld6t+zKGfDcXjfELdbcBAh9RQlAp7LIumUjQ2s7fjKg=";
        };
      });
    })
  ];
  environment.systemPackages = with pkgs; [
    mangohud
    gamescope
    # (prismlauncher.override {jdks = [jdk21];})
    # innoextract # can extract gog installers without windows or wine
  ];
}
