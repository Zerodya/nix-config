{ pkgs, lib, desktop, config, inputs, ... }:

{
  imports = [
      ./hardware-configuration.nix
      ./sops.nix

      # Desktop
      ../../../system/desktop/environment/default.nix

      # Modules
      ../../../system/modules/gaming/default.nix
      ../../../system/modules/gaming/eva01.nix
      ../../../system/modules/denuvowo-hypervisor.nix
      ../../../system/modules/llm.nix
      ../../../system/modules/packet-tracer.nix
      ../../../system/modules/rt-audio.nix
  ];

  networking.hostName = desktop;

  # Manage the lab VMs on melchior and balthasar (qemu+ssh://<host>/system)
  programs.virt-manager.enable = true;

  # Static LAN IP (the labs' firewalls allow only this address) and routes to the labs
  networking.networkmanager.ensureProfiles.profiles.lan = let lan = import ../../lan.nix; in {
    connection = { id = "lan"; type = "ethernet"; interface-name = "enp4s0"; autoconnect-priority = 100; };
    ipv4 = {
      method = "manual";
      address1 = "${lan.eva01}/24,${lan.gateway}";
      dns = lib.concatStringsSep ";" config.networking.nameservers;
      route1 = "${lan.labs.melchior}.0/24,${lan.melchior}";
      route2 = "${lan.labs.balthasar}.0/24,${lan.balthasar}";
    };
    ipv6.method = "auto";
  };

  # Kernel
  nixpkgs.overlays = [ inputs.nix-cachyos-kernel.overlays.pinned ];
  boot = {
    kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest;
    extraModulePackages = with config.boot.kernelPackages; [ zenpower ];
    kernelParams = [ 
      "loglevel=3" 
      "quiet"
      "amd_pstate=passive"
      "initcall_blacklist=acpi_cpufreq_init"
      "threadirqs" 
      "transparent_hugepage=always" 
      "split_lock_mitigate=0"
    ];
    initrd.kernelModules = [ "amdgpu" ];
    kernelModules = [ 
      "zenpower" 
      "cpufreq_ondemand" 
      "cpufreq_conservative" 
      "cpufreq_powersave"
      "ntsync"
    ];
    kernel.sysctl = { 
      "vm.swappiness" = 10; # Prefers ram over swap
      "vm.max_map_count" = 2147483642; # SteamOS default
    };
    blacklistedKernelModules = [ "tdx" ];
  };

  # sched_ext kernel scheduler
  services.scx-loader = {
    enable = true;
    config.default_sched = "scx_lavd";
  };

  # Hardware
  hardware.graphics = {
    enable = true; # Mesa
    enable32Bit = true; #32-bit graphics support (for Steam)
    extraPackages = with pkgs; [ 
      # Video Acceleration API
      libva-vdpau-driver
    ];
  };
  hardware.i2c.enable = true;

  # GPU options
  services.xserver = {
    videoDrivers = [ "amdgpu" ];
    deviceSection = ''
      Option "TearFree" "False"
      Option "VariableRefresh" "True"
    '';
  };

  # Environment
  environment.variables = {
    AMD_VULKAN_ICD = "RADV";
    MESA_SHADER_CACHE_MAX_SIZE = "12G";
    WINEPREFIX = "/home/alpha/.wine";
  };

  # Firewall
  networking.firewall = { 
    enable = true;
    allowedTCPPortRanges = [ 
      { from = 1714; to = 1764; } # KDE Connect
    ];  
    allowedUDPPortRanges = [ 
      { from = 1714; to = 1764; } # KDE Connect
    ];  
  };

  # Btrfs 
  services.btrfs.autoScrub = {
    enable = true;
    interval = "monthly";
    fileSystems = [ "/" ];
  };

}