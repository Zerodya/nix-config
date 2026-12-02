{ pkgs, lib, ... }:
{
  # --- MANUAL STEPS ---
  # 1. Download CiscoPacketTracer_901_Ubuntu_64bit.deb: `https://www.netacad.com/resources/lab-downloads`
  # 2. Add it to the Nix Store: `nix-store --add-fixed sha256 CiscoPacketTracer_901_Ubuntu_64bit.deb`

  # Packet tracer log in can be subverted if there is no internet connection
  # so use firejail to isolate packet tracer into its own network namespace
  # when running
  programs.firejail = {
    enable = true;
    wrappedBinaries = {
      packettracer9 = {
        executable = lib.getExe pkgs.cisco-packet-tracer_9;

        # Will still want a .desktop entry as the package is not directly added
        desktop = "${pkgs.cisco-packet-tracer_9}/share/applications/cisco-packet-tracer-9.desktop";

        extraArgs = [
          # This should make it run in isolated netns, preventing internet access
          "--net=none"

          # firejail is only needed for network isolation so no futher profile is needed
          "--noprofile"

          # Packet tracer doesn't play nice with dark QT themes so this
          # should unset the theme. Uncomment if you have this issue.
          # ''--env=QT_STYLE_OVERRIDE=""''
        ];
      };
    };
  };
}
