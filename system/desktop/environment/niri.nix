{ pkgs, inputs, ... }:
{
  imports = [ 
    inputs.niri.nixosModules.niri
    inputs.nirinit.nixosModules.nirinit
    inputs.dms-plugin-registry.nixosModules.default
    inputs.dfiles.nixosModules.dux-files
  ];

  disabledModules = [ "programs/dux-files.nix" ];


  ###########################
  #          Niri           #
  ###########################

  nixpkgs.overlays = [ inputs.niri.overlays.niri ];
  
  programs.niri = {
    enable = true;
    package = pkgs.niri-stable;
  };

  niri-flake.cache.enable = false;

  # Save open windows and restore them to their workspaces at login
  services.nirinit = {
    enable = true;
    # Already launched by spawn-at-startup (eva01)
    settings.skip.apps = [
      "signal"
      "steam"
      "REAPER"
      "steam_proton"
      "org.rncbc.qpwgraph"
      "com.github.wwmm.easyeffects"
      "org.openrgb.OpenRGB"
    ];
  };

  # Portal setup
  xdg.portal = {
    config.niri.default = ["gnome" "gtk"];
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      xdg-desktop-portal-gnome
    ];
  };

  # Disable Niri polkit (will use DankMaterialShell polkit instead)
  security.polkit.enable = true;
  systemd.user.services.niri-flake-polkit.enable = false;
  
  # Environment for Electron apps
  environment.sessionVariables.NIXOS_OZONE_WL = "1";


  ###########################
  #         DuxShell        #
  ###########################

  programs.dux-shell = 
  {
    enable = true;
    systemd.enable = false;

    # Latest quickshell
    quickshell.package = inputs.quickshell.packages.${pkgs.stdenv.hostPlatform.system}.quickshell;
    
    # Plugins
    plugins = {
      dankActions.enable = true;
      audioInhibit.enable = true;
      linuxWallpaperEngine.enable = true;
      mpvpaperWallpaper.enable = true;
    };
  };

  # Dux Files
  programs.dux-files.enable = true;
}
